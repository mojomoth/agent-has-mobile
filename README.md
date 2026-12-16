# Agent Has Mobile

Give a shell-capable agent an Android phone on x86_64 Linux. Use the agent's own vision and ADB, or delegate natural language tasks to Google Artemis.

```sh
./setup.sh --deps --accept-licenses
./phone start
./phone settings
./phone shot
./phone stop
```

Use the license flag only if authorized to accept the Android SDK licenses. Test on a disposable machine. MIT licensed.
