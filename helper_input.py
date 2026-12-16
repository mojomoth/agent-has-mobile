"""Run with the pinned Artemis environment. No LLM call is needed."""
import os
import sys

from artemis.clients.accessibility_client import AccessibilityClient

client = AccessibilityClient(os.environ["ANDROID_SERIAL"])
try:
    client.connect()
    if not client.send_text(sys.stdin.read()):
        sys.exit("Focus an editable field before typing.")
finally:
    client.disconnect()
