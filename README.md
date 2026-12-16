# Agent Has Mobile

Give your cloud agent an Android phone. [한국어](README.ko.md)

## Tell your agent

> https://github.com/mojomoth/agent-has-mobile 설치해줘

Or in English, **Install https://github.com/mojomoth/agent-has-mobile**

The agent sets up Android, starts the emulator and verifies a screenshot. Once it's ready, just ask for a mobile task. No extra API key.

## Try a mobile request

- “On mobile, open Settings, tap Network & internet and show me the screen. Leave the switches alone.”
- “Install the APK I attached on your phone. Open the app and send me a screenshot of the first screen.”
- “On your phone, search Android Settings for ‘Battery’ and tell me the current charge.”

<p>
  <img src="docs/settings.png" width="230" alt="Android Settings before tapping Network and internet">
  <img src="docs/network.png" width="230" alt="Network and internet after the tap">
</p>

## For the installing agent

Clone this repository and run `./install.sh` from the checkout. Keep the process alive until it reports Android ready. Verify the printed PNG and leave the phone running. Use the installed `~/.local/share/agent-has-mobile/bin/phone` for subsequent requests. [Commands and requirements](docs/usage.md)

Use an x86_64 Linux machine with a persistent shell, installation privileges and authorization to accept the [Android SDK licenses](https://developer.android.com/studio/terms). KVM is recommended. Without it, boot can take 10–20 minutes. Returning images requires a host that can attach files.

[MIT](LICENSE) · [Android tests](https://github.com/mojomoth/agent-has-mobile/actions/workflows/android.yml)
