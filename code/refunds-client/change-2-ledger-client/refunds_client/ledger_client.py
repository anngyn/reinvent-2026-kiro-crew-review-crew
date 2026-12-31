"""Client for the ledger service."""

import random
import time

from refunds_client.transport import TransportTimeout, post_json


class LedgerClient:
    """Posts entries to the ledger service.

    timeout_s is the request timeout in seconds. Timed-out requests are
    retried with exponential backoff and jitter, reusing the idempotency key.
    """

    def __init__(
        self,
        base_url,
        timeout_s=1.5,
        retries=4,
        backoff_s=0.25,
        post=post_json,
        sleep=time.sleep,
    ):
        self.base_url = base_url.rstrip("/")
        self.timeout_s = timeout_s
        self.retries = retries
        self.backoff_s = backoff_s
        self._post = post
        self._sleep = sleep

    def post_entry(self, account_id, amount_cents, idempotency_key):
        payload = {"account_id": account_id, "amount_cents": amount_cents}
        headers = {"Idempotency-Key": idempotency_key}
        for attempt in range(self.retries + 1):
            try:
                return self._post(
                    f"{self.base_url}/entries", payload, headers, self.timeout_s
                )
            except TransportTimeout:
                if attempt == self.retries:
                    raise
                self._sleep(self.backoff_s * (2**attempt) + random.uniform(0, 0.1))
