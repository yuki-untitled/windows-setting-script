# Drive Hide Tools — Hide the drives you specify in File Explorer

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

Drives you rarely touch directly, such as data or backup drives, can lead to mistakes when they are listed in File Explorer. This tool hides the drive letters you specify from the File Explorer list and lets you show them again when you need them.

## What It Does (What)

### Usage

1. Run `Drive Hide Tools.bat`.
   * **To apply to all users of the PC**: right-click it and choose **Run as administrator**.
   * **To apply only to yourself**: double-click it.
2. Enter the drive letters to hide and press `Enter`.
   * **`D` / `D E` / `D,E`**: hide the specified drives
   * **`0`**: go back to showing all drives
   * **`quit`**: exit
   * **No input**: show the menu again
3. After writing, the tool asks "Restart File Explorer to apply the change? (Y/N)". With `Y`, File Explorer restarts. In either case, the menu returns after 2 seconds.

### Scope

| How it is run | Written to | Shown as |
|:---|:---|:---|
| Run as administrator | `HKLM` (all users) | Machine-wide (all users) |
| Normal run | `HKCU` (only the user who ran it) | Per-user (current user only) |

### How Input Is Handled

* Input is read one character at a time. Spaces and commas are skipped as separators, so `DE`, `D E` and `D,E` mean the same. Upper and lower case are not distinguished.
* `A`, `B` and `C` are not hidden; the tool shows that they were skipped (so that the system drive is not hidden by mistake).
* Characters other than `A`–`Z` are ignored.
* Each input replaces the previous one (it does not add to the previous input).

### Registry Changes

The DWORD value `NoDrives` in `<HKLM or HKCU>\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer`. The value is the sum of the values of the drives to hide (A = 1, B = 2, C = 4, D = 8, ..., Z = 33554432). When `0` is entered, `NoDrives` = `0` is written.

## Acceptance Criteria

1. **Run as administrator**: "Machine-wide (all users)" is shown, and the value is written to `HKLM`.
2. **Normal run**: "Per-user (current user only)" is shown, and the value is written to `HKCU`.
3. **Enter `D,E`**: `NoDrives` = `24` is written, and the hidden drives "D E" and the value `24` are shown.
4. **Enter `de` or `DE`**: same result as 3.
5. **Enter `C D`**: the tool shows that C was skipped, and `NoDrives` = `8` is written.
6. **Enter only `C`, or `123`**: an error saying there are no valid drive letters is shown, and the registry is not changed.
7. **Enter `0`**: `NoDrives` = `0` is written, and the tool shows that all drives will be shown.
8. **No input**: nothing is written, and the menu is shown again.
9. **Enter `quit`**: the tool exits.
10. **Answer `Y` to the restart question**: File Explorer restarts. With anything other than `Y`, it does not restart.
11. **Press `Enter` without input at the restart question from the second round on**: the previous answer is not used, and File Explorer does not restart.
12. **Writing fails**: an error and items to check are shown, and the menu returns.

## Constraints and Related Features

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* The `HKLM` and `HKCU` settings are stored separately. A reset with `0` writes only to the side that matches how the tool was run at that time.
* Only the display in File Explorer is hidden; the drives can still be accessed by entering their path.

## Change History

* 2026-12-22: Unified the spec format across the repository and removed implementation details (How) (the explanation of the bit arithmetic). Also fixed a bug where the restart question reused the previous answer, and added acceptance criterion 11.
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
