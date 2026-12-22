# Edge Remover — Remove Microsoft Edge (Chromium and AppX) and its related data

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

Microsoft Edge cannot be uninstalled from **Apps & features** in Windows. This tool removes an unused Edge together with what remains of it, such as its update service, shortcuts and registry entries. Because some apps depend on the WebView2 runtime, you can choose whether to keep WebView2.

> [!WARNING]
> **Removal cannot be undone (there is no restore option).** After Edge is removed, Windows Update may keep failing. **Install all Windows updates while Edge is still installed, and remove it after that.**

## What It Does (What)

### Usage

1. Right-click `Edge Remover.bat` and choose **Run as administrator**.
2. Enter a number and press `Enter`.
   * **`1`**: remove Edge (including the AppX package / keep WebView2)
   * **`2`**: remove Edge and WebView2 (including the AppX package)
   * **`3`**: remove only the AppX package of Edge (keep Chromium Edge and WebView2). Use this to remove the AppX package left after Chromium Edge was removed
   * **`4`**: exit
3. Answer `Y` to the confirmation to start the removal. With anything other than `Y`, the menu returns.
4. When it finishes, the menu returns. Taskbar pins disappear after File Explorer restarts.

### What Each Mode Removes

| Removed | `1` Edge (incl. AppX) | `2` Edge + WebView2 (incl. AppX) | `3` AppX only |
|:---|:---:|:---:|:---:|
| Edge itself (`Microsoft\Edge`) | ✔ | ✔ | |
| The AppX package of Edge (all users), its leftover registry entries, and its folders in `SystemApps` / `WindowsApps` | ✔ | ✔ | ✔ |
| Edge Update (services `edgeupdate` / `edgeupdatem` / `microsoftedgeelevationservice`, tasks `\MicrosoftEdge*`, `EdgeUpdate` folders) | ✔ | ✔ | |
| Edge shortcuts on the desktop, Start menu and taskbar of all users | ✔ | ✔ | |
| Edge registry entries (HKLM and each user, including the `microsoft-edge:` protocol association) | ✔ | ✔ | |
| `System32\MicrosoftEdge*.exe` | ✔ | ✔ | |
| `EdgeCore` (the engine) | All but the version used by WebView2 | All | |
| WebView2 runtime (system-wide, and the per-user installation of the account that runs the tool) | | ✔ | |

* The **AppX package of Edge** is Edge registered in Windows as an app package (packages matching `*microsoftedge*`, such as `Microsoft.MicrosoftEdge` of the old EdgeHTML Edge and `Microsoft.MicrosoftEdge.Stable` registered by Chromium Edge). Windows registers it as non-removable, so it cannot be removed in the usual way.
* Mode `1` keeps the WebView2 registration (`EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}`). If the version of WebView2 in use cannot be determined, no `EdgeCore` folder is removed, so as not to break WebView2.
* Mode `1` also removes Edge Update, so the WebView2 that is kept no longer updates automatically.
* The registry of users who are not signed in (`NTUSER.DAT` / `UsrClass.dat`) is loaded only during cleanup and released afterwards.

#### Examples of Apps That Need WebView2 (they stop working with `2`)

Windows Mail, Microsoft Photos (editing features), the Xbox app, the PowerToys File Explorer add-ons, Roblox, Quicken, Eclipse IDE, and apps built with Tauri (OmniGet, Readest, and others)

### Getting the Required Files

Removal uses the Edge uninstaller `setup.exe` (used only by `1` and `2`) and `System.Data.SQLite.dll`. For both, the file for the CPU architecture (x64 / x86) is searched for in this order:

1. The same folder as the script
2. `%TEMP%`
3. If found in neither, it is downloaded to `%TEMP%` from commit `79146734` of [ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge)

* The SHA256 of the file is checked wherever it was found, and files that do not match are not used. If neither 1 nor 2 has a matching file, step 3 runs. If the downloaded file does not match either, it is deleted and the tool aborts.
* Downloaded files are kept in `%TEMP%` and used on the next run.
* When there is no network connection, the tool aborts without downloading.
* To use the tool offline, put the files in the same folder as the script beforehand ("Downloading the Files for Offline Use" below, or the steps in [DOWNLOADS.txt](./DOWNLOADS.txt)). The file names, URLs and SHA256 values are listed in [DOWNLOADS.txt](./DOWNLOADS.txt) and in the table in the Japanese [README.md](./README.md#必要なファイルの取得). These files are not included in the repository (they are excluded by `.gitignore`).

### Downloading the Files for Offline Use

`Download Offline Files.bat` downloads the files above, on a PC with internet access, into the same folder as `Edge Remover.bat`. Copy the whole folder, and `Edge Remover.bat` can run on the offline PC.

1. Double-click `Download Offline Files.bat` to run it (admin rights are not required).
2. Choose the number that matches the PC you will use offline.
   * **`1`**: 64-bit (`setup.x64.exe` / `System.Data.SQLite.x64.dll`)
   * **`2`**: 32-bit (`setup.x86.exe` / `System.Data.SQLite.x86.dll`)
   * **`3`**: both 64-bit and 32-bit
   * **`4`**: exit
3. The result for each file is shown.
   * **`OK`**: downloaded, and the SHA256 matched
   * **`SKIP`**: a file with a matching SHA256 already exists, so it was not downloaded
   * **`FAILED`**: could not be downloaded, or the SHA256 did not match (the file is not kept)

### Following Upstream

This tool is pinned to a specific upstream commit (`79146734`) and does not pick up upstream changes automatically. This keeps unreviewed code and binaries out of a tool that runs with admin rights. Instead, GitHub Actions (`.github/workflows/upstream-check.yml`) detects new upstream changes and reports them in an issue.

* **When it checks**: every Monday at 9:00 (Japan time). It can also be run manually from the Actions page.
* **When an issue is opened**: when files under `Batch/` or `_Source/` have changed on upstream `main` after the pinned commit. Changes only to other files (such as README) do not open an issue.
* **What the issue contains**: a link to the diff page, the list of changed files and commits, the SHA256 of the 4 files in the latest upstream version (whether they changed from the current values, and whether any file was removed), and a checklist for the update.
* **Work when taking in changes**: port the upstream diff to `Edge Remover.bat`, update the pinned commit and SHA256 in 4 places (`Edge Remover.bat`, `Download Offline Files.bat`, `DOWNLOADS.txt`, the Japanese README) and the pinned commit in this English README, and test on a VM or similar.

## Acceptance Criteria

### `Edge Remover.bat`

1. **Run without admin rights**: an error is shown, and the tool exits.
2. **Run on an architecture other than x64 / x86**: an error is shown, and the tool exits.
3. **Enter something other than `1`–`4` in the menu**: an error is shown, and the menu returns.
4. **Answer anything other than `Y` to the confirmation**: nothing is removed, and the menu returns.
5. **Run each mode**: only the items marked ✔ in "What Each Mode Removes" are removed.
6. **After running `1`**: WebView2's `EdgeCore\<version in use>` folder and the `EdgeUpdate\Clients\{F3017226-...}` key remain.
7. **The SHA256 of a required file does not match, or it cannot be downloaded**: the reason is shown and the tool aborts before starting the removal, and the menu returns.
8. **Run without `-debug`**: no log file is created in the script's folder.
9. **Run with `-debug`**: a detailed log (including the Edge uninstaller's log) is written to `Edge Remover_dbg.log` in the same folder as the script.
10. **After it finishes**: no user registry hive loaded by this tool remains under `HKU`.
11. **After it finishes**: the temporary link `System.Data.SQLite.dll` remains neither in the script's folder nor in `%TEMP%`.
12. **Run with `-debug -lang en` or `-lang en -debug`**: both show English screens and write the same log as in 9.

### `Download Offline Files.bat`

1. **Choose a number**: only the files for the chosen architecture are saved in the same folder as the script.
2. **A file with a matching SHA256 already exists**: it is not downloaded, and `SKIP` is shown.
3. **The download fails, or the SHA256 does not match**: `FAILED` is shown, and the file (including a partly written one) is not left in the folder.
4. **All files are `OK` or `SKIP`**: success is shown. If any file is `FAILED`, a warning with the count is shown. In both cases the menu returns.
5. **Enter something other than `1`–`4`, or press `Enter` without input from the second round on**: an error is shown, the menu returns, and the previously chosen operation is not run.

### Upstream Change Detection (`.github/workflows/upstream-check.yml`)

1. **The pinned commit is the same as upstream `main`**: no issue is opened, and the run ends successfully.
2. **`Batch/` or `_Source/` changed after the pinned commit**: an issue with the label `upstream-update` is opened.
3. **Only files other than `Batch/` and `_Source/` changed after the pinned commit**: no issue is opened, and the run ends successfully.
4. **Upstream moves further while an `upstream-update` issue is open**: no new issue is created; the title and body of the open issue are updated to the latest content, and a comment says so.
5. **The open issue already covers the same upstream commit**: nothing is changed.
6. **No issue is open, and a closed issue with the same title exists**: nothing is done (it is treated as decided not to act on). For update issues, the title is determined by the upstream commit; for "pinned commit not found" issues, by the pinned commit. So neither issue is opened again for the same situation after it was closed.
7. **The pinned commit is not found upstream** (the repository was deleted or its history rewritten): an issue saying the comparison failed is opened.
8. **The pinned commit or SHA256 values differ among the 4 places, or `README.en.md` does not contain the pinned commit**: the workflow fails.

## Constraints and Related Features

### Prerequisites and Constraints

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* **Admin rights are required**: the tool does not elevate itself.
* **Arguments**: `-debug` (write a detailed log) and `-lang ja|en` (display language) can be given in any order.
* **Supported architectures**: x64 / x86 only. ARM64 and others are not supported.
* **Per-user AppX cleanup**: covers the account that runs the tool and SYSTEM. If elevated with the credentials of a different administrator account, the original user's part is covered only by the all-users removal.
* **Scheduled GitHub Actions runs**: GitHub stops scheduled runs in public repositories with no activity for 60 days. If they stop, re-enable them from the Actions page.

### Source

Based on `Batch/Both.bat`, `Edge.bat` and `Edge-Appx.bat` (commit `79146734`) of [ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge) (CC0 1.0), reorganized into a single menu-driven script.

## Change History

* 2026-12-22: Merged the 3 upstream batch files into one that lets you choose whether to keep WebView2, and added it. Admin rights handling and logging follow the repository's policy, and the upstream bug of not releasing loaded user hives was fixed.
* 2026-12-22: Added `Download Offline Files.bat` and `DOWNLOADS.txt` so that the tool can be used on offline PCs.
* 2026-12-22: Added upstream change detection with GitHub Actions, so that upstream updates are noticed while keeping the pinned commit.
* 2026-12-22: Unified the spec format across the repository and removed implementation details (How).
* 2026-12-22: Closing a "pinned commit not found" issue did not stop the same issue from being opened again the next week, so closed issues are now matched by exact title (upstream change detection, acceptance criterion 6).
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
