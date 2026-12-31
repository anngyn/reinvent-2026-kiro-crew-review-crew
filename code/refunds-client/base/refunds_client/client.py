"""Client for the refunds service."""

from refunds_client.transport import post_json


class RefundsClient:
    """Creates refunds on the refunds service.

    timeout_s is the request timeout in seconds.
    """

    def __init__(self, base_url, timeout_s=2.0, post=post_json):
        self.base_url = base_url.rstrip("/")
        self.timeout_s = timeout_s
        self._post = post

    def create_refund(self, order_id, amount_cents, idempotency_key):
        if amount_cents <= 0:
            raise ValueError("amount_cents must be positive")
        return self._post(
            f"{self.base_url}/refunds",
            {"order_id": order_id, "amount_cents": amount_cents},
            {"Idempotency-Key": idempotency_key},
            self.timeout_s,
        )
