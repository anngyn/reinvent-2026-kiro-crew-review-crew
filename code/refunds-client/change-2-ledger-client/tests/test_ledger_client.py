import unittest

from refunds_client.ledger_client import LedgerClient
from refunds_client.transport import TransportError, TransportTimeout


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


class LedgerClientTest(unittest.TestCase):
    def test_post_entry(self):
        post = FakePost([{"entry_id": "e-1"}])
        client = LedgerClient("https://ledger.internal", post=post)

        result = client.post_entry("acct-7", 1250, "key-1")

        self.assertEqual(result["entry_id"], "e-1")
        url, payload, headers, _ = post.calls[0]
        self.assertEqual(url, "https://ledger.internal/entries")
        self.assertEqual(payload, {"account_id": "acct-7", "amount_cents": 1250})
        self.assertEqual(headers["Idempotency-Key"], "key-1")

    def test_retries_timeouts_with_same_key(self):
        post = FakePost([TransportTimeout("slow"), TransportTimeout("slow"), {"entry_id": "e-2"}])
        client = LedgerClient("https://ledger.internal", post=post, sleep=lambda s: None)

        client.post_entry("acct-7", 300, "key-2")

        self.assertEqual(len(post.calls), 3)
        self.assertEqual({c[2]["Idempotency-Key"] for c in post.calls}, {"key-2"})

    def test_does_not_retry_http_errors(self):
        post = FakePost([TransportError(409)])
        client = LedgerClient("https://ledger.internal", post=post, sleep=lambda s: None)
        with self.assertRaises(TransportError):
            client.post_entry("acct-7", 300, "key-3")
        self.assertEqual(len(post.calls), 1)


if __name__ == "__main__":
    unittest.main()
