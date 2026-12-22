# Windows Native NVMe Driver Switcher — Check which driver your NVMe SSD uses and remove the enable flags written by earlier versions

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

Earlier versions wrote 3 unofficial FeatureManagement flags to enable the Native NVMe driver (`nvmedisk.sys`), which comes from Windows Server 2025, on Windows 11. Windows 11 25H2 reportedly ignores these flags since around March 2026, so a PC can still have the flags while actually running the standard driver.

On PCs where the flags were written in the past, this tool lets you check which driver is actually in use and remove the leftover flags.

### Background: State of Native NVMe (as researched in December 2026)

* **Officially supported only on Windows Server 2025**: Microsoft has published an opt-in procedure using `1176759950` for Windows Server 2025 with the October 2025 update (2510-B) or later. No official procedure or release date for Windows 11 clients has been announced.
* **The flag method on Windows 11 has been blocked**: the community reports that the flags are ignored from around 25H2 build 26200.8117 (KB5086672, March 2026). Sources differ on the exact build, and Microsoft has given no official explanation.
* **Only unofficial methods remain**: methods using ViVeTool and others circulate, but the origin of the IDs cannot be verified and they may stop working with future updates. This repository does not use them.
* **Reported side effects of enabling it**: BitLocker asks for the recovery key, vendor tools such as Samsung Magician no longer see the drive, backup software such as Acronis / Veeam loses track of the disk, and Safe Mode fails to boot.

## What It Does (What)

### Usage

1. Right-click `Windows Native NVMe Driver Switcher.bat` and choose **Run as administrator**.
2. The current state is shown at the top of the screen.
   * **Driver in use**: `nvmedisk.sys` (Native) / `stornvme.sys` (standard) / unknown
   * **Remaining flags**: how many of the flags in the table below remain in the registry, and their IDs
3. Enter a number and press `Enter`.
   * **`1`**: remove the remaining flags (after a restart, the standard driver `stornvme.sys` is used)
   * **`2`**: exit

### Flags to Remove

The following DWORD values under `HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides`. All of them were written by earlier versions.

| Value name | Notes |
|:---|:---|
| `735209102` | Said to be the main flag that enables Native NVMe |
| `1853569164` | Said to be an extension flag |
| `156965516` | Reportedly makes `DISM /ScanHealth` falsely detect corruption while it remains |

### Detecting the Driver in Use

| Shown as | Condition |
|:---|:---|
| `nvmedisk.sys` (Native) | The driver service `nvmedisk` is running |
| `stornvme.sys` (standard) | `nvmedisk` is stopped and `stornvme` is running |
| Unknown | Both are stopped (no NVMe SSD, or a vendor driver is in use) |

* The driver does not change until a restart, so the check runs only once, when the tool starts.

## Acceptance Criteria

1. **Run without admin rights**: an error is shown, the tool exits, and the registry is not changed.
2. **`nvmedisk` is running at startup**: "Running on nvmedisk.sys (Native NVMe)" is shown.
3. **`nvmedisk` is stopped and `stornvme` is running at startup**: "Running on stornvme.sys (standard)" is shown.
4. **Both are stopped at startup**: "Unknown" is shown.
5. **The menu is shown while flags remain**: the ID of each remaining flag and "Remaining flags <remaining>/3" are shown.
6. **Choose `1` while flags remain**: only the remaining flags are removed, and `REMOVED` / `NOT FOUND` / `FAILED` is shown for each flag. If all are removed, `[SUCCESS]` is shown; if any fails, `[WARNING]` with "removed/found" is shown.
7. **Choose `1` while no flags remain**: "No flags to remove." is shown, and the registry is not changed.
8. **Enter something other than `1` or `2`**: an error is shown, and the menu returns after 2 seconds.
9. **Press `Enter` without input from the second round on**: the previous operation is not run; it is treated the same as 8.

## Constraints and Related Features

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* Removing the flags does not switch the driver until a restart.
* The official Windows Server 2025 key `1176759950` has never been written by this tool, so it is not removed.
* The folder and file names keep the name from the time when the enable option existed (Switcher).
* References:
  [Microsoft Tech Community (Server 2025 announcement)](https://techcommunity.microsoft.com/t5/windows-server-news-and-best/announcing-native-nvme-in-windows-server-2025-ushering-in-a-new/ba-p/4477353) /
  [Thomas-Krenn Wiki](https://www.thomas-krenn.com/en/wiki/Activation_of_native_NVME_driver_in_Windows_Server_2025) /
  [Tom's Hardware](https://www.tomshardware.com/software/windows/microsoft-blocks-the-registry-hack-trick-that-unlocked-native-nvme-performance-on-windows-11) /
  [Windows Central](https://www.windowscentral.com/microsoft/windows-11/microsoft-shuts-down-windows-11-registry-hack-native-nvme-ssd-support) /
  [WinBuzzer (2026-03-24)](https://winbuzzer.com/2026/03/24/microsoft-blocks-registry-hack-faster-nvme-driver-windows-11-xcxwbn/) /
  [iTechGuides (2026-08-18)](https://www.itechguides.com/microsoft-appears-to-disable-the-nvme-registry-tweak-in-windows-11-insider-builds/) /
  [SysAdminDoc/win11-nvme-driver-patcher](https://github.com/SysAdminDoc/win11-nvme-driver-patcher)

## Change History

* 2026-12-22: The enable flags became ignored on Windows 11 25H2 and the status display no longer matched the actual driver, so the enable option was removed and the tool now only detects the actual driver and removes the flags.
* 2026-12-22: Unified the spec format across the repository and removed implementation details (How).
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
