import unittest

from refunds_client import RefundsClient
from refunds_client.transport import TransportTimeout


class FakePost:
    def __init__(self, replies):
        self.replies = list(replies)
        self.calls = []

    def __call__(self, url, payload, headers, timeout_s):
        self.calls.append((url, payload, headers, timeout_s))
        reply = self.replies.pop(0)
        if isinstance(reply, Exception):
            raise reply
        return reply


class RefundsClientTest(unittest.TestCase):
    def test_create_refund_sends_idempotency_key(self):
        post = FakePost([{"refund_id": "r-1", "status": "pending"}])
        client = RefundsClient("https://refunds.internal", post=post)

        result = client.create_refund("o-42", 1250, "key-1")

        self.assertEqual(result["refund_id"], "r-1")
        url, payload, headers, timeout_s = post.calls[0]
        self.assertEqual(url, "https://refunds.internal/refunds")
        self.assertEqual(payload, {"order_id": "o-42", "amount_cents": 1250})
        self.assertEqual(headers["Idempotency-Key"], "key-1")
        self.assertEqual(timeout_s, 2.0)

    def test_rejects_non_positive_amount(self):
        client = RefundsClient("https://refunds.internal", post=FakePost([]))
        with self.assertRaises(ValueError):
            client.create_refund("o-42", 0, "key-1")

    def test_retries_after_timeout(self):
        post = FakePost([TransportTimeout("slow"), {"refund_id": "r-2"}])
        sleeps = []
        client = RefundsClient(
            "https://refunds.internal", post=post, sleep=sleeps.append
        )

        result = client.create_refund("o-43", 500, "key-2")

        self.assertEqual(result["refund_id"], "r-2")
        self.assertEqual(len(post.calls), 2)
        self.assertEqual(sleeps, [0.5])

    def test_gives_up_after_max_attempts(self):
        post = FakePost([TransportTimeout("slow")] * 3)
        client = RefundsClient(
            "https://refunds.internal", post=post, sleep=lambda s: None
        )
        with self.assertRaises(TransportTimeout):
            client.create_refund("o-44", 500, "key-3")
        self.assertEqual(len(post.calls), 3)


if __name__ == "__main__":
    unittest.main()
