"""LLM client (Ollama + OpenAI-compatible) using only the standard library."""
import json
import re
import time
import urllib.error
import urllib.request

from .errors import InvalidResponseError, LLMError


def extract_json(text):
    """Parse a JSON object from model output (tolerates fences / extra prose)."""
    if not text or not text.strip():
        raise InvalidResponseError("Model returned an empty response.")
    cleaned = text.strip()
    fence = re.search(r"```(?:json)?\s*(.*?)```", cleaned, re.DOTALL | re.IGNORECASE)
    if fence:
        cleaned = fence.group(1).strip()
    try:
        data = json.loads(cleaned)
    except json.JSONDecodeError:
        start, end = cleaned.find("{"), cleaned.rfind("}")
        if start == -1 or end <= start:
            raise InvalidResponseError("Model response contains no JSON object.")
        try:
            data = json.loads(cleaned[start:end + 1])
        except json.JSONDecodeError as e:
            raise InvalidResponseError(f"Model response is not valid JSON: {e}")
    if not isinstance(data, dict):
        raise InvalidResponseError("Model response JSON is not an object.")
    return data


class LLMClient:
    def __init__(self, config, logger=None):
        self.config = config
        self.logger = logger

    # ---- transport (patched in tests) ----------------------------------
    def _post(self, url, payload, headers):
        body = json.dumps(payload).encode("utf-8")
        req = urllib.request.Request(url, data=body, method="POST")
        req.add_header("Content-Type", "application/json")
        for k, v in headers.items():
            req.add_header(k, v)
        try:
            with urllib.request.urlopen(req, timeout=self.config.timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            detail = ""
            try:
                detail = e.read().decode("utf-8", "replace")[:500]
            except Exception:
                pass
            retryable = e.code in (408, 429) or e.code >= 500
            raise LLMError(f"HTTP {e.code} from {url}: {detail}", retryable=retryable)
        except urllib.error.URLError as e:
            raise LLMError(f"Cannot connect to {url}: {e.reason}", retryable=True)
        except (TimeoutError, OSError) as e:
            raise LLMError(f"Connection problem with {url}: {e}", retryable=True)
        except json.JSONDecodeError as e:
            raise InvalidResponseError(f"Server returned non-JSON body: {e}")

    # ---- provider calls -------------------------------------------------
    def _chat(self, system, user):
        c = self.config
        messages = [
            {"role": "system", "content": system},
            {"role": "user", "content": user},
        ]
        headers = dict(c.extra_headers)
        if c.provider == "ollama":
            payload = {
                "model": c.model,
                "messages": messages,
                "stream": False,
                "options": {"temperature": c.temperature},
            }
            if c.json_mode:
                payload["format"] = "json"
            data = self._post(f"{c.base_url}/api/chat", payload, headers)
            try:
                return data["message"]["content"]
            except (KeyError, TypeError):
                raise InvalidResponseError(f"Unexpected Ollama response shape: {str(data)[:200]}")
        # openai_compatible
        if c.api_key:
            headers["Authorization"] = f"Bearer {c.api_key}"
        payload = {"model": c.model, "messages": messages, "temperature": c.temperature}
        if c.json_mode:
            payload["response_format"] = {"type": "json_object"}
        data = self._post(f"{c.base_url}/chat/completions", payload, headers)
        try:
            return data["choices"][0]["message"]["content"] or ""
        except (KeyError, IndexError, TypeError):
            raise InvalidResponseError(f"Unexpected API response shape: {str(data)[:200]}")

    # ---- public API -------------------------------------------------------
    def _log(self, stage, attempt, system, user, output, error, started):
        if self.logger:
            self.logger.log(
                stage=stage, attempt=attempt, provider=self.config.provider,
                model=self.config.model, system=system, input=user,
                output=output, error=error, duration_s=time.time() - started,
            )

    def _save_rejected(self, stage, attempt, output, reason):
        """Keep the raw response and reason even if validation rejects it."""
        if not self.logger or output is None:
            return
        try:
            folder = self.logger.path.parent / "rejected_responses"
            folder.mkdir(parents=True, exist_ok=True)
            stem = f"{stage.replace(':', '_')}_attempt_{attempt}"
            (folder / (stem + ".txt")).write_text(output, encoding="utf-8")
            (folder / (stem + "_error.txt")).write_text(reason, encoding="utf-8")
        except OSError:
            pass  # saving a diagnostic must not hide the original failure

    def complete_json(self, stage, system, user, validator=None):
        """Call the LLM and return a validated dict.

        Retries up to config.max_attempts on connection errors and on
        invalid/unvalidatable responses. Every attempt is logged.
        """
        max_attempts = self.config.max_attempts
        last_error = None
        prompt = user
        for attempt in range(1, max_attempts + 1):
            started = time.time()
            output = None
            try:
                output = self._chat(system, prompt)
                data = extract_json(output)
                if validator:
                    data = validator(data)
                self._log(stage, attempt, system, prompt, output, None, started)
                return data
            except LLMError as e:
                self._save_rejected(stage, attempt, output, str(e))
                last_error = e
                self._log(stage, attempt, system, prompt, output, str(e), started)
                if not e.retryable:
                    raise
                if isinstance(e, InvalidResponseError):
                    prompt = (
                        user + "\n\nYour previous answer was rejected: "
                        f"{e}\nReturn ONLY a corrected, complete JSON object."
                    )
                elif attempt < max_attempts and self.config.retry_delay:
                    time.sleep(self.config.retry_delay * attempt)
        raise LLMError(
            f"LLM call for stage '{stage}' failed after {max_attempts} attempt(s): {last_error}",
            retryable=False,
        )
