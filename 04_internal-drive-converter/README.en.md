# Internal Drive Converter — Remove internal SATA drives from the list of removable devices

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

Because of features such as motherboard hot-plug support, internal SATA drives are sometimes treated as removable devices. The internal drives are then listed under "Safely Remove Hardware and Eject Media" on the taskbar, and you may remove one by mistake. This tool makes the drives on the ports you specify be treated as internal drives, so they are not shown in this list.

## What It Does (What)

### Usage

1. Right-click `Internal Drive Converter.bat` and choose **Run as administrator**.
2. Enter a value and press `Enter`.
   * **Bus numbers (`0`, `0 5`, `0,5`, and so on)**: treat the drives on the specified ports as internal
   * **`R`**: remove the setting and return all drives to their original treatment
   * **`E`, or no input**: exit
3. The change takes effect after the PC restarts.

### Finding the Bus Number

In Device Manager, open the properties of the target disk drive and check the Bus Number shown under **Location**.

### How Input Is Handled

* Only digits, spaces and commas can be used.
* Each number separated by a space or comma is treated as one port.
* Each input replaces the previous one (it does not add to the previous input).

### Registry Changes

The multi-string value (REG_MULTI_SZ) `TreatAsInternalPort` in `HKLM\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device`. Each number entered is written as one line. Choosing `R` removes this value.

## Acceptance Criteria

1. **Run without admin rights**: an error is shown, the tool exits, and the registry is not changed.
2. **Enter `0 5`**: 2 lines, `0` and `5`, are written to `TreatAsInternalPort` (the last `5` is not lost), and success and "Restart to apply" are shown.
3. **Enter `0,5`**: same result as 2.
4. **Enter `5` after `3` was written**: `TreatAsInternalPort` contains only the single line `5`.
5. **Input that contains characters other than digits, spaces and commas, such as `0a` or `-1`**: an error is shown, and the registry is not changed.
6. **Enter only spaces or commas**: an error is shown, and the registry is not changed.
7. **Enter `R` while the value exists**: `TreatAsInternalPort` is removed, and success is shown. If the value does not exist, completion is shown as `[INFO]`.
8. **Enter `E`, or press `Enter` without input**: the tool exits.
9. **Press `Enter` without input from the second round on**: the previous input is not written again, and the tool exits.

## Constraints and Related Features

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* It works only on ports driven by the standard Windows SATA AHCI controller driver (`storahci`). It has no effect with Intel Rapid Storage Technology (RST) or AMD RAID drivers.
* A PC restart is required for the change to take effect.

## Change History

* 2026-12-22: Unified the spec format across the repository and removed implementation details (How) (how termination and input validation work). Also fixed a bug where pressing only Enter wrote the previous input again, and added acceptance criterion 9.
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
