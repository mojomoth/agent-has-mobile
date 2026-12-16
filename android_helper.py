"""Device helpers running inside the private Python environment."""
import os
import sys


def has_content():
    from PIL import Image

    with Image.open(sys.stdin.buffer) as image:
        # Ignore persistent status and navigation bars during app transitions.
        w, h = image.size
        area = image.crop((0, h // 10, w, h * 9 // 10)).convert("RGB")
        return any(low != high for low, high in area.getextrema())


def interact(action):
    import uiautomator2

    device = uiautomator2.connect(os.environ["ANDROID_SERIAL"])
    try:
        if action == "ui":
            print(device.dump_hierarchy())
        else:
            device.send_keys(sys.stdin.read())
    finally:
        device.stop_uiautomator()


if __name__ == "__main__":
    if sys.argv[1] == "screen":
        sys.exit(0 if has_content() else 2)
    interact(sys.argv[1])
