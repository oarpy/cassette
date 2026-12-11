#!/usr/bin/env python3
"""Minimal greetd for tests: speaks the real IPC protocol on a Unix socket.

Every message is a native-endian u32 length followed by JSON. One password
unlocks any user; every request is appended to a log (secrets redacted) so
the test can check what the greeter asked greetd to launch.

    fake-greetd.py <socket> <log> <password>
"""
import json
import os
import socket
import struct
import sys

sock_path, log_path, password = sys.argv[1:4]


def recv_exact(conn, size):
    data = b""
    while len(data) < size:
        chunk = conn.recv(size - len(data))
        if not chunk:
            return None
        data += chunk
    return data


def recv(conn):
    header = recv_exact(conn, 4)
    if header is None:
        return None
    (length,) = struct.unpack("=I", header)
    body = recv_exact(conn, length)
    return None if body is None else json.loads(body)


def send(conn, message):
    data = json.dumps(message).encode()
    conn.sendall(struct.pack("=I", len(data)) + data)


def log(entry):
    with open(log_path, "a") as f:
        f.write(json.dumps(entry) + "\n")


if os.path.exists(sock_path):
    os.unlink(sock_path)
server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
server.bind(sock_path)
server.listen(4)

while True:
    conn, _ = server.accept()
    while True:
        request = recv(conn)
        if request is None:
            break
        kind = request.get("type")
        if kind == "post_auth_message_response":
            ok = request.get("response") == password
            log({"type": kind, "accepted": ok})
            if ok:
                send(conn, {"type": "success"})
            else:
                send(conn, {"type": "error", "error_type": "auth_error", "description": "authentication failed"})
            continue
        log(request)
        if kind == "create_session":
            send(conn, {"type": "auth_message", "auth_message_type": "secret", "auth_message": "Password: "})
        else:  # start_session, cancel_session
            send(conn, {"type": "success"})
    conn.close()
