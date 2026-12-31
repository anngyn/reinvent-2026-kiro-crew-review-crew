"""Small JSON-over-HTTP transport. Tests replace `post_json` with a fake."""

import json
import socket
import urllib.error
import urllib.request


class TransportTimeout(Exception):
    """The request did not finish within the timeout it was given."""


class TransportError(Exception):
    """The service answered with an HTTP error status."""

    def __init__(self, status, body=b""):
        super().__init__(f"HTTP {status}")
        self.status = status
        self.body = body


def post_json(url, payload, headers, timeout_s):
    """POST `payload` as JSON and return the decoded JSON reply."""
    request = urllib.request.Request(
        url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", **headers},
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=timeout_s) as response:
            return json.loads(response.read() or b"{}")
    except (socket.timeout, TimeoutError) as exc:
        raise TransportTimeout(str(exc)) from exc
    except urllib.error.HTTPError as exc:
        raise TransportError(exc.code, exc.read()) from exc
