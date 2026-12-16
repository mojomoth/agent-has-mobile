"""Enter Unicode in the focused field on the selected device."""
import os
import sys

import uiautomator2

device = uiautomator2.connect(os.environ["ANDROID_SERIAL"])
try:
    device.send_keys(sys.stdin.read())
finally:
    device.stop_uiautomator()
