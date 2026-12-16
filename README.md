# Agent Has Mobile

[![Android](https://github.com/mojomoth/agent-has-mobile/actions/workflows/android.yml/badge.svg)](https://github.com/mojomoth/agent-has-mobile/actions/workflows/android.yml) · [한국어](README.ko.md) · [Agent instructions](SKILL.md)

<img src="docs/settings.png" width="215" align="right" alt="Android Settings captured from the Linux CI emulator">

Give a cloud agent an Android phone. It can install an APK, read the screen, tap a label, and send the resulting PNG back to chat. The default path uses the agent's own model and a Python standard-library CLI. No separate model key or server required.

**Try this in a shell-capable agent**

> Clone https://github.com/mojomoth/agent-has-mobile and read SKILL.md. Set up a phone on this Linux machine. Open Android Settings, tap Network & internet, and attach a screenshot of the new page. Leave all switches unchanged.

The agent needs a persistent Linux shell, permission to install dependencies and a way to attach files. Browser-only access is insufficient. The agent must read the skill and use its own attachment tool.

<br clear="right">

## Set up one phone

Use x86_64 Ubuntu 24.04 with outbound HTTPS. Budget at least 2 vCPUs, 6 GB RAM and 15 GB free disk as a starting point. Prefer a machine with read/write access to `/dev/kvm`. The first boot can take several minutes.

```bash
git clone https://github.com/mojomoth/agent-has-mobile
cd agent-has-mobile
./setup.sh --deps
./phone start
./phone settings
./phone ui
./phone tap 'Network & internet'
./phone shot network.png
```

From the Linux test run, see [Settings](docs/settings.png) and [Network & internet after the tap](docs/network.png).

- Run setup as the agent account. Only `--deps` uses apt and requires root or sudo. Omit it when system packages are already available. The script installs Google's command-line tools, platform-tools, emulator and an Android 14 Google APIs x86_64 image under `~/.local/share/agent-has-mobile`.
- Review the [Android SDK terms](https://developer.android.com/studio/terms). For unattended setup, use `./setup.sh --deps --accept-licenses` only when authorized to accept **all SDK licenses**. Android components are downloaded from Google and keep their own terms.
- A desktop window opens on the current X display, or on a private Xvfb display if `DISPLAY` is unset. Use `./phone start --headless` for no window. No browser viewer or remote desktop service is required.
- `./phone doctor` shows the chosen device, display, KVM access and tool paths. `./phone stop` shuts down the managed emulator. Installed apps and data survive restarts. Run one task at a time per phone.

## Control it from chat

Ask the agent to follow [SKILL.md](SKILL.md). It should inspect the UI, take an action, then check the result. The agent can translate a request in any language into commands.

| Command | Result |
| --- | --- |
| `./phone install /path/to/app.apk` | Install or update a trusted local APK, preserving existing data |
| `./phone open com.example.app` | Launch the package's default activity |
| `./phone ui` | Read UI labels and bounds, skipping password nodes |
| `./phone tap 'Apps'` | Tap one exact label, failing on ambiguous matches |
| `./phone tap 360 640` | Tap using original PNG pixel coordinates |
| `./phone swipe 360 950 360 350` | Scroll down |
| `./phone type 'hello world'` | Enter printable ASCII into the focused field, excluding literal `%s` |
| `./phone type --helper '안녕하세요'` | Append Unicode using the Artemis accessibility helper |
| `./phone enter`, `./phone back`, `./phone home` | Send Android keys |
| `./phone shot result.png` | Save a PNG and print its absolute path. Defaults to `phone.png` |

Use a universal or x86_64-compatible APK. The default image has no Play Store. Split APK bundles, apps requiring hardware attestation, DRM content and ARM-only binaries may need another device. Some apps block captures or expose no UI labels. Inspect the PNG before attaching it.

## Optional Google Artemis

Use [Artemis](https://github.com/google/artemis/tree/351ca8422f7b5b54e80a9c1ce03a222e02415b6b) to delegate a natural-language goal directly. Set `GEMINI_API_KEY` through the host's secret manager. This downloads additional Python packages via uv and uses a separate model account.

```bash
./setup.sh --deps --artemis
./phone start
./phone run '안드로이드 설정에서 배터리 화면을 열어 줘'
```

For Unicode input alone, install with `--artemis`, tap an editable field, then run `./phone type --helper '안녕하세요'`. This installs and enables an accessibility service on the device and requires no API key.

The wrapper passes the goal to Artemis Flash in standalone mode for the selected device. It saves `phone.png` even on a nonzero Artemis exit. Inspect the final image before claiming success. The default time limit is 300 seconds. Override with `./phone run --timeout 600 'Open Settings'`.

Artemis can install an accessibility helper, save traces locally and send screen contents to the model provider, which may incur charges. Use a disposable test account. Keep keys, screenshots, UI output and traces private. The CLI does not configure global MCP clients.

## Cloud troubleshooting

- **No KVM**. The CLI requests experimental software emulation and waits up to 20 minutes by default. This can be very slow or fail. Prefer KVM or use an existing device. See [Android acceleration](https://developer.android.com/studio/run/emulator-acceleration).
- **Already have Android**. With Python 3.9+ and adb on PATH, export `MOBILE_SERIAL` from `adb devices` and skip setup. The CLI will never stop this device. Only connect through an authorized local or private transport. Keep ADB and emulator ports off the public internet.
- **Boot fails**. Check `./phone doctor` and `~/.local/share/agent-has-mobile/emulator.log`. If a desktop display is stale, stop the managed phone and use `env -u DISPLAY ./phone start`. If your host kills background processes between shell calls, use a persistent terminal or VM.
- **Customize**. Keep the same exported variables for setup and subsequent commands. `MOBILE_HOME` selects the private data directory, `MOBILE_SDK` selects an existing SDK, `MOBILE_API` selects the Android API level (default 34), and `MOBILE_PORT` selects an even emulator console port (default 5580). Use absolute paths. A different API level creates a separate virtual device.

## Verification

Run `python3 -m unittest discover -s tests -v` without Android. [GitHub Actions](.github/workflows/android.yml) boots real emulators, builds a permission-free test APK, checks the foreground activity, navigates Settings, and saves PNGs. The Artemis test uses a local Gemini HTTP fixture with deterministic actions. It tests the integration and device state, not a live model's reasoning. Manual workflow runs also exercise a minimal Ubuntu container and CPU-only boot.

[MIT](LICENSE) covers this repository's code. SDKs, system images, apps and Artemis retain their respective licenses.
