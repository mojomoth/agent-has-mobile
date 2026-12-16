# Agent reference

Run `./install.sh` as the agent account from the repository. On Ubuntu 24.04 it installs system packages through apt with root or passwordless sudo, downloads Android 14 and ADB, prepares Unicode input, installs the local phone command and registers instructions under `~/.agents/skills/agent-has-mobile`. It accepts licenses for the required SDK packages. A desktop window uses the current display or private Xvfb. The installer boots the device, opens Settings on a newly created phone, checks a PNG at `~/.local/share/agent-has-mobile/ready.png` and leaves it running.

Use a persistent x86_64 Linux shell with outbound HTTPS. Budget 2 vCPUs, 6 GB RAM and 15 GB free disk to start. Without package privileges, the host must already provide the dependencies listed in [setup.sh](../setup.sh). For interactive SDK license review, run `./setup.sh --deps` before installation.

## Actions

Use `~/.local/share/agent-has-mobile/bin/phone` anywhere, `phone` if the new link is on PATH, or `./phone` inside the checkout. Run one action at a time and inspect the result. If Android cannot provide UI labels, the installer includes local English and Korean screenshot OCR. Check recognized labels against the image before acting.

| Command | Action |
| --- | --- |
| `phone settings` | Open Android Settings |
| `phone install /path/to/app.apk` | Install or update a trusted local APK |
| `phone open com.example.app` | Launch an app by package |
| `phone ui` | Get screen labels and bounds |
| `phone tap 'Network & internet'` | Tap a unique visible label |
| `phone tap 360 640` | Tap original screenshot coordinates |
| `phone swipe 360 950 360 350` | Scroll down |
| `phone type '안녕하세요'` | Type in the focused field. Unicode input may use the clipboard or install a keyboard |
| `phone enter`, `phone back`, `phone home` | Send system keys |
| `phone shot result.png` | Save a PNG and print its absolute path |
| `phone doctor` | Check SDK, storage, display and KVM |
| `phone stop` | Shut down, preserving apps and data |
| `phone start --headless` | Start without a desktop window |

Actions restart a stopped managed device. The installed phone retries blank frames during transitions and reports an error if the display stays blank. Inspect the final PNG before attaching it. Keep sensitive data out of screenshots. Use a test account and a universal or x86_64-compatible APK. The default image has no Play Store. Some apps require physical hardware or block screenshots.

## Troubleshooting

- Check `~/.local/share/agent-has-mobile/emulator.log` if boot fails. For a stale desktop display, run `env -u DISPLAY phone start`. For slow hosts, try `phone start --timeout 2400`.
- Keep the same environment across calls. Optional overrides include `MOBILE_HOME` (private data), `MOBILE_SDK` (SDK), `MOBILE_API` (default 34) and `MOBILE_PORT` (even console port, default 5580). Use absolute paths.
- For an existing authorized device with ADB, skip the managed installer and set `MOBILE_SERIAL` to the exact serial. Basic commands work with Python 3.9+ and ADB. Keep ADB ports private.
- The agent handles natural language directly. Older standalone model commands are retired. From a previous version, update the checkout and rerun `./install.sh`. The managed phone retains its data.

[Android CI](../.github/workflows/android.yml) runs the installer on real emulators. Local tests use `python3 -m unittest discover -s tests -v`. Android components and third-party dependencies retain their own licenses.
