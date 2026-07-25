#!/usr/bin/env python3

"""Send an A2S_INFO query and print the dedicated server name."""

import socket
import sys


REQUEST = b"\xff\xff\xff\xffTSource Engine Query\x00"
RESPONSE_HEADER = b"\xff\xff\xff\xff"


def receive_response(sock: socket.socket, host: str, port: int) -> bytes:
    sock.sendto(REQUEST, (host, port))
    response, _ = sock.recvfrom(4096)

    # Current GoldSrc servers require the challenge from an initial response.
    if response.startswith(RESPONSE_HEADER + b"A") and len(response) >= 9:
        sock.sendto(REQUEST + response[5:9], (host, port))
        response, _ = sock.recvfrom(4096)

    return response


def main() -> int:
    if len(sys.argv) != 3:
        print(f"usage: {sys.argv[0]} HOST PORT", file=sys.stderr)
        return 2

    host = sys.argv[1]
    port = int(sys.argv[2])

    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.settimeout(2)
        response = receive_response(sock, host, port)

    if not response.startswith(RESPONSE_HEADER + b"I") or len(response) < 7:
        print("invalid A2S_INFO response", file=sys.stderr)
        return 1

    name = response[6:].split(b"\x00", 1)[0].decode("utf-8", errors="replace")
    print(f"A2S_INFO: {name}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        raise SystemExit(1) from error
