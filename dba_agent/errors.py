"""Exception types used across the project."""


class DBAAgentError(Exception):
    """Base class for all expected, user-reportable errors."""


class ConfigError(DBAAgentError):
    """Missing or invalid configuration."""


class PromptError(DBAAgentError):
    """Prompt file missing or template variable missing."""


class SessionError(DBAAgentError):
    """Session cannot be found, read, or written."""


class LLMError(DBAAgentError):
    """LLM call failed (connection, HTTP, empty reply...)."""

    def __init__(self, message, retryable=True):
        super().__init__(message)
        self.retryable = retryable


class InvalidResponseError(LLMError):
    """The model answered, but not with usable/valid content."""
