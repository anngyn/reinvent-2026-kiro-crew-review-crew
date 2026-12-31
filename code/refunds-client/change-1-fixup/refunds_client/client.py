"""Client for the refunds service."""

import time

from refunds_client.transport import TransportError, TransportTimeout, post_json

RETRYABLE_STATUS = {429, 500, 502, 503, 504}


class RefundsClient:
    """Creates refunds on the refunds service.

    timeout_s is the request timeout in seconds. Timeouts, 429 and 5xx
    answers are retried up to max_attempts times with exponential backoff.
    """

    def __init__(
        self,
        base_url,
        timeout_s=2.0,
        max_attempts=3,
        backoff_s=0.5,
        post=post_json,
        sleep=time.sleep,
    ):
        if max_attempts < 1:
            raise ValueError("max_attempts must be at least 1")
        self.base_url = base_url.rstrip("/")
        self.timeout_s = timeout_s
        self.max_attempts = max_attempts
        self.backoff_s = backoff_s
        self._post = post
        self._sleep = sleep

    def create_refund(self, order_id, amount_cents, idempotency_key):
        if amount_cents <= 0:
            raise ValueError("amount_cents must be positive")
        for attempt in range(self.max_attempts):
            try:
                return self._post(
                    f"{self.base_url}/refunds",
                    {"order_id": order_id, "amount_cents": amount_cents},
                    {"Idempotency-Key": idempotency_key},
                    self.timeout_s,
                )
            except TransportError as exc:
                if exc.status not in RETRYABLE_STATUS or attempt == self.max_attempts - 1:
                    raise
            except TransportTimeout:
                if attempt == self.max_attempts - 1:
                    raise
            self._sleep(self.backoff_s * (2**attempt))
