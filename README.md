# Charge Strip

Charge Strip is a portable Windows 11 utility that puts battery levels, media controls, and PC resources within reach of the taskbar.

**Status · Beta development.** This branch has no release download yet. Build a local test package using the instructions below.

| Windhawk tray integration | PC Resources dashboard |
| --- | --- |
| ![Headset and spare-battery icons beside CPU and RAM readings in the Windows notification area](docs/windhawk-tray.png) | ![Six resource cards for CPU, RAM, GPU, the system drive, download, and upload](docs/pc-resources.png) |

## Choose a taskbar layout

| Mode | What it shows | Requirements |
| --- | --- | --- |
| **Standalone** | A compact strip with battery icons, a Windows media session, and a resources button. Media and resources expand inside the strip. | Windows 11 x64 |
| **Windhawk integration** | Separate battery and resource buttons between the existing Island Media Controls player and the Windows tray. | Windows 11 x64, a horizontal taskbar, Windhawk, and Island Media Controls 1.0.0 or 1.0.15 |

The screenshots show the optional Windhawk mode. Charge Strip uses local Windows counters and device readings. It does not send telemetry. The integration shares a small local readings file with the mod.

## Install a test build

1. Build the ZIP as described under [Build from source](#build-from-source).
2. Extract **Charge-Strip-Windows-x64.zip** into a folder you plan to keep.
3. Run **ChargeStrip.exe** to show the standalone strip. Open **Open Settings.cmd** to configure it. The launcher can open Settings in an already running copy.
4. To start at sign-in, enable **Run with Windows** and select **Save**. Settings opens on demand.

The portable executable is unsigned, so Windows may display a publisher warning. Compare the archive hash with the adjacent **SHA256SUMS.txt**.

```powershell
Get-FileHash .\Charge-Strip-Windows-x64.zip -Algorithm SHA256
Get-Content .\SHA256SUMS.txt
```

### Standalone controls

- Hover over the battery icons for device names and percentages. The compact strip can show up to two selected batteries.
- Click the media section to open the player. Windows determines which sources and actions are available. YouTube in Chrome and Spotify were exercised during development.
- Click the resource chip to open your selected metrics. In **Settings → PC Resources**, choose the metrics, order, and scale style for the resource panel.
- Right-click the strip for Settings, refresh, or exit. Use **Open Settings.cmd** if the taskbar is too crowded to display the strip.
- In Settings, use the module checkboxes and arrows to change visibility and order. Choose **Position** for automatic placement beside the tray or manual X/Y positioning. The editor supports Ukrainian, Russian, and English.

### Optional Windhawk integration

Start with a working installation of **Island Media Controls 1.0.0 or 1.0.15**. From a source checkout, run `.\windhawk\Build-IslandMedia.ps1` in PowerShell. It uses the original mod source from the local Windhawk installation and builds a matching library. Then run `.\windhawk\Set-IslandMediaLibrary.ps1` in an administrator PowerShell. Keep this checkout and its generated rollback record until you restore the mod. An upstream Windhawk mod update can replace the integration library. Rebuild and reapply the integration for the new version once it is supported.

Open Charge Strip Settings, enable **Embed in existing Island Media Controls**, and save. Keep Charge Strip running in the background. Island Media Controls continues to supply the player, and Charge Strip supplies the battery and resource buttons beside it.

- **Batteries** opens device names, percentages, and connection status.
- **PC Resources** opens the overview. Click a card for up to five processes, with a live ranking for CPU, RAM, and GPU. CPU is each process's share of total CPU time. RAM is its resident working set. GPU is its busiest reported engine.
- **System drive**, **Download**, and **Upload** show their system-wide values in the overview. Their process views report that per-process data is unavailable. Use **Back** or **Esc** to return to the overview.

## Device compatibility

| Device or source | Development check |
| --- | --- |
| SteelSeries Arctis Nova Pro Wireless, USB base `1038:12E0` | Verified separate headset and spare-battery readings from the base and compared them with SteelSeries GG. |
| HyperX Pulsefire Haste 2 Wireless, USB receiver `03F0:0D97` | Verified percentage and charging status on hardware. |
| HyperX Pulsefire Haste 2 Wireless, USB receiver `03F0:0F98` | Supported query path. Hardware revision unverified. |
| HyperX Cloud Alpha Wireless, USB receiver `03F0:098D` | Receiver detected. No charge reading was returned during testing. |
| PC battery and Bluetooth accessories | Uses readings reported by Windows. Availability depends on the device and connection mode. |

An em dash means a reading is unavailable. For the Arctis headset, Charge Strip requests one Windows notification per low-charge cycle at **25% or below** while discharging. The alert rearms at **35%**. The cycle logic has been tested with simulated readings.

## Update or remove

Preferences are stored per user in `%LOCALAPPDATA%\Charge Strip\settings.xml`. To update, exit Charge Strip and replace the extracted files in the same folder. If you move the program, open Settings from the new location and save with **Run with Windows** enabled to update the startup shortcut.

To remove Charge Strip, turn off **Run with Windows** and save. In Windhawk mode, use `.\windhawk\Set-IslandMediaLibrary.ps1 -Restore` as administrator from the checkout used to install the integration. Then exit Charge Strip via the standalone strip menu or Task Manager and delete the extracted folder. You can also remove the local settings folder if you want to clear your preferences.

## Build from source

Use Windows 11 x64 and the in-box .NET Framework compiler. Run these commands in Command Prompt from the repository root.

| Command | Result |
| --- | --- |
| `"Start Charge Strip.cmd"` | Build if needed and start the app |
| `"Start Charge Strip.cmd" /settings` | Build if needed and open Settings |
| `"Start Charge Strip.cmd" /build` | Rebuild and run after you exit any active copy |
| `"Start Charge Strip.cmd" /package` | Create the portable ZIP and SHA-256 checksum in `build\` |

[Changelog](CHANGELOG.md) · [Previous releases](https://github.com/EternalSecond/charge-strip-private/releases) · [Release checklist](docs/release-checklist.md) · [MIT License](LICENSE)

The optional integration adapts Island Media Controls by usho and preserves its original MIT attribution.

### Protocol references

- [SteelSeries Arctis HID protocol](https://github.com/TimP4w/HaloDaemon-plugins/blob/main/steelseries_arctis/docs/protocol.md)
- [HyperX Pulsefire Haste 2 battery protocol](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor/blob/main/docs/hyperx_haste_2.md)
- [HyperX Cloud Alpha HID battery protocol](https://github.com/FedeltaMedia/hyperx-cloud-alpha-battery#technical-details)
