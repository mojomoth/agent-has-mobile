# Install for the user

When asked to install this repository, run `./install.sh` from the checkout in a persistent Linux shell. This installs dependencies, accepts the required Android SDK licenses, starts a private emulator and checks a screenshot. Use it where installation and license acceptance are authorized. Do not ask the user to read files, run commands or request Android separately.

Wait for completion. Without KVM the first boot can take 10–20 minutes. If a command times out, inspect the installation and resume with `./phone start` and `./phone shot` when provisioning is complete. Verify the PNG, leave the phone running and reply in the user's language with a short confirmation and one example request. Report a genuine permission or platform blocker precisely.

For mobile tasks, follow the action and screenshot instructions in [SKILL.md](SKILL.md).
