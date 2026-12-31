import unittest

from refunds_client import RefundsClient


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


if __name__ == "__main__":
    unittest.main()
