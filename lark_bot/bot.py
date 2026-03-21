#!/usr/bin/env python3
"""Lark (Feishu) bot — receives messages via WebSocket, runs tasks, sends results back."""

import json
import logging
import os
import subprocess
import sys
import threading

import lark_oapi as lark
from lark_oapi.api.im.v1 import (
    CreateMessageRequest,
    CreateMessageRequestBody,
    P2ImMessageReceiveV1,
    ReplyMessageRequest,
    ReplyMessageRequestBody,
)

logger = logging.getLogger("lark-bot")

# ---------------------------------------------------------------------------
# Config
# ---------------------------------------------------------------------------

APP_ID = os.environ.get("LARK_APP_ID", "")
APP_SECRET = os.environ.get("LARK_APP_SECRET", "")
TASK_COMMAND = os.environ.get("TASK_COMMAND", "echo")
LOG_LEVEL = os.environ.get("LOG_LEVEL", "INFO").upper()


def _build_client() -> lark.Client:
    return (
        lark.Client.builder()
        .app_id(APP_ID)
        .app_secret(APP_SECRET)
        .log_level(lark.LogLevel.DEBUG if LOG_LEVEL == "DEBUG" else lark.LogLevel.INFO)
        .build()
    )


# ---------------------------------------------------------------------------
# Task runner
# ---------------------------------------------------------------------------

def run_task(text: str, timeout: int = 300) -> str:
    """Run TASK_COMMAND with *text* as argument and return stdout."""
    try:
        result = subprocess.run(
            [TASK_COMMAND, text],
            capture_output=True,
            text=True,
            timeout=timeout,
        )
        output = result.stdout.strip()
        if result.returncode != 0:
            stderr = result.stderr.strip()
            output = f"[exit {result.returncode}]\n{stderr}\n{output}".strip()
        return output or "(no output)"
    except subprocess.TimeoutExpired:
        return f"[timeout after {timeout}s]"
    except FileNotFoundError:
        return f"[command not found: {TASK_COMMAND}]"
    except Exception as e:
        return f"[error: {e}]"


# ---------------------------------------------------------------------------
# Message handler
# ---------------------------------------------------------------------------

def _extract_text(data: P2ImMessageReceiveV1) -> str:
    """Extract plain text from a received message event."""
    msg = data.event.message
    if msg.message_type != "text":
        return f"[unsupported message type: {msg.message_type}]"
    try:
        content = json.loads(msg.content)
        return content.get("text", "")
    except (json.JSONDecodeError, TypeError):
        return msg.content or ""


def _reply(client: lark.Client, message_id: str, text: str) -> None:
    """Reply to a message by message_id."""
    # Truncate very long responses to fit Lark limits
    if len(text) > 4000:
        text = text[:3950] + "\n\n...(truncated)"

    request = (
        ReplyMessageRequest.builder()
        .message_id(message_id)
        .request_body(
            ReplyMessageRequestBody.builder()
            .msg_type("text")
            .content(json.dumps({"text": text}))
            .build()
        )
        .build()
    )
    response = client.im.v1.message.reply(request)
    if not response.success():
        logger.error("Failed to reply: %s %s", response.code, response.msg)


def _handle_message(data: P2ImMessageReceiveV1, client: lark.Client) -> None:
    """Process one incoming message: extract text → run task → reply."""
    text = _extract_text(data)
    message_id = data.event.message.message_id
    sender = data.event.sender.sender_id.open_id

    logger.info("Received from %s: %s", sender, text[:100])

    if not text or text.startswith("[unsupported"):
        _reply(client, message_id, "Sorry, only text messages are supported.")
        return

    # Run task in a thread so the event handler returns quickly
    def _task():
        _reply(client, message_id, "⏳ Processing...")
        result = run_task(text)
        _reply(client, message_id, result)

    threading.Thread(target=_task, daemon=True).start()


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def main():
    if not APP_ID or not APP_SECRET:
        print(
            "Error: LARK_APP_ID and LARK_APP_SECRET must be set.\n"
            "Copy .env.example to .env and fill in your credentials.",
            file=sys.stderr,
        )
        sys.exit(1)

    logging.basicConfig(
        level=getattr(logging, LOG_LEVEL, logging.INFO),
        format="%(asctime)s [%(name)s] %(levelname)s %(message)s",
    )

    client = _build_client()

    event_handler = (
        lark.EventDispatcherHandler.builder("", "")
        .register_p2_im_message_receive_v1(
            lambda data: _handle_message(data, client)
        )
        .build()
    )

    ws = lark.ws.Client(
        APP_ID,
        APP_SECRET,
        event_handler=event_handler,
        log_level=lark.LogLevel.DEBUG if LOG_LEVEL == "DEBUG" else lark.LogLevel.INFO,
    )

    logger.info("Starting Lark bot (WebSocket mode)...")
    logger.info("Task command: %s", TASK_COMMAND)
    ws.start()


if __name__ == "__main__":
    main()
