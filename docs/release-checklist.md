# Release checklist

## Prepare the package

- [ ] Choose a version and move the relevant Unreleased entries into that section of the changelog.
- [ ] Review the README and screenshots for outdated instructions, private media titles, account information, and local paths.
- [ ] From a clean checkout on Windows 11 x64, run `"Start Charge Strip.cmd" /package` in Command Prompt.
- [ ] Extract `build\Charge-Strip-Windows-x64.zip` into a new folder. Compare its SHA-256 hash with `build\SHA256SUMS.txt`.

## Verify the extracted build

- [ ] Run `ChargeStrip.exe` and `Open Settings.cmd`. Reopen both launchers and confirm there is one running instance.
- [ ] Save a layout, restart, and confirm the settings persist. Verify sign-in with **Run with Windows** enabled, then check that disabling it removes the startup shortcut.
- [ ] Check the two Arctis readings where the hardware is available. Check one low-charge alert per cycle and rearming after recovery.
- [ ] Open all six resource cards in Windhawk mode. Verify live CPU, RAM, and GPU rankings and the unavailable state for disk and network process data.
- [ ] Test Windhawk install, startup with Charge Strip arriving later, and restore against the documented mod version. Verify the standalone mode on a test system without Windhawk.

## Publish when approved

- [ ] Attach the ZIP and `SHA256SUMS.txt` to the corresponding version. Include tested Windows and Windhawk versions, device coverage, and known limitations in the release notes.
- [ ] Link the README download button to the tested release. Keep local logs, preferences, test executables, and generated mod binaries out of source control.
