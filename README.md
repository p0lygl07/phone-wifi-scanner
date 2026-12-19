# Phone Wi-Fi Scanner

A Windows PowerShell 5.1 utility and DuckyScript/BadUSB launcher that parses `netsh wlan show networks mode=bssid` output into structured local telemetry and flags common mobile/hotspot SSID keywords.

## What It Does
- **Block-aware BSSID parsing:** Preserves SSID, BSSID, authentication, encryption, signal percentage, channel, and radio type relationships.
- **Summary metrics:** Calculates total unique SSIDs, total BSSIDs, average/peak signal strength, and per-channel BSSID counts.
- **Keyword hints (non-authoritative):** Flags SSIDs matching common phone/hotspot strings (`iPhone`, `Android`, `Galaxy`, `Pixel`, `Hotspot`, `Mobile`, `Phone`, `OnePlus`, `Xiaomi`, `Redmi`) as *unverified hints* only.
- **Local JSON output:** Writes a timestamped report to `%USERPROFILE%\Desktop\wlan_stats.json`.

## Usage

### Run Directly (PowerShell 5.1)
    powershell -NoP -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\wlan_stats.ps1"

### Run via DuckyScript / BadUSB Launcher
    REM Authorized local wireless diagnostics launcher
    DELAY 1200
    GUI r
    DELAY 500
    STRING powershell -NoP -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\wlan_stats.ps1"
    ENTER

## Notes & Caveats
- **SSID filtering is not verification:** Broadcast SSID strings can be spoofed or randomized and do not confirm device hardware or ownership.
- **Empty results:** Ensure Wi-Fi is enabled and Windows Location Services are active if `netsh wlan` returns zero BSSID records.
- **Authorized use only:** Run only on workstations and networks you own or are explicitly authorized to assess.
