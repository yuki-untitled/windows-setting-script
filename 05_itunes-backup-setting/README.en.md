# iTunes Backup Setting — Turn the automatic iTunes backup on or off when syncing an iPhone / iPad

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

Every time you sync an iPhone or iPad with iTunes, an automatic backup starts, and the sync takes longer to finish. For times when you just want to sync quickly, this tool lets you stop the automatic backup and turn it back on.

## What It Does (What)

### Usage

1. Quit iTunes.
2. Double-click `iTunes Backup Setting.bat` to run it (admin rights are not required).
3. Enter a number or letter and press `Enter`.
   * **`0`**: enable automatic backup (the iTunes default)
   * **`1`**: disable automatic backup
   * **`q`**: exit
4. The change takes effect the next time iTunes starts.

### Setting Changed

Sets the iTunes setting `DeviceBackupsDisabled` to `0` (back up automatically) or `1` (do not back up automatically).

### Target iTunes

The tool searches in the following order and applies the setting only to the first one found.

1. `iTunes.exe` that can be run as a command (such as the Microsoft Store version)
2. `%ProgramFiles%\iTunes\iTunes.exe`
3. `%ProgramFiles(x86)%\iTunes\iTunes.exe`

## Acceptance Criteria

1. **Run while iTunes is running**: a warning to quit iTunes is shown, the tool exits, and the setting is not changed.
2. **Choose `0`**: `DeviceBackupsDisabled` becomes `0`, and an automatic backup runs the next time you sync with iTunes.
3. **Choose `1`**: `DeviceBackupsDisabled` becomes `1`, and no automatic backup runs the next time you sync with iTunes.
4. **iTunes exists in more than one location**: the setting is applied only to the first one found in the search order.
5. **iTunes is not found**: an error is shown, and the menu returns.
6. **iTunes is found but applying the setting fails**: `[SUCCESS]` is not shown; `[ERROR]` says the setting could not be applied, and the menu returns.
7. **Enter something other than `0`, `1` or `q`, or press `Enter` without input**: an error is shown, and the menu returns after 2 seconds.
8. **Enter `q`**: the tool exits.

## Constraints and Related Features

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* Whether iTunes is running is checked only once, when the tool starts. Starting iTunes while the menu is open is not detected.

## Change History

* 2026-12-22: Unified the spec format across the repository and removed implementation details (How) (how the setting change is invoked).
* 2026-12-22: "[SUCCESS] The setting was applied." was shown even when applying the setting failed, so `[ERROR]` is now shown on failure (acceptance criterion 6).
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
