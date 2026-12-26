# Windows Setting Scripts (windows-setting-script)

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

This repository contains one-shot batch scripts (`.bat`) that lighten Windows 11, customize what File Explorer shows, tune the storage driver setup, and control how applications behave.

Every script is menu-driven, so you can apply a setting or return to the default state (one-step reset) at any time. (`06_edge-remover` and `07_app-remover` are removal tools and have no restore option.)

## 📂 Folders and What Each Script Does

Each tool has its own folder with its own documentation. See the `README.en.md` in each folder for details and cautions.

| Folder / script | What it does | Admin rights | Takes effect |
|:---|:---|:---:|:---:|
| [**`01_nvme-driver-switcher`**](./01_nvme-driver-switcher/README.en.md)<br>└ `Windows Native NVMe Driver Switcher.bat` | Shows which driver (Native / standard) your NVMe SSD actually uses, and removes the Native NVMe enable flags written by earlier versions (the enable option has been removed). | **Required** | Restart |
| [**`02_explorer-customizer`**](./02_explorer-customizer/README.en.md)<br>└ `Win11 Home and Gallery Delete.bat` | Hides "Home" and "Gallery" in the File Explorer navigation pane. | **Required** | Immediate |
| [**`03_drive-hide-tools`**](./03_drive-hide-tools/README.en.md)<br>└ `Drive Hide Tools.bat` | Hides the drive letters you specify (D, E, ...) in File Explorer. | Auto-detected | Immediate |
| [**`04_internal-drive-converter`**](./04_internal-drive-converter/README.en.md)<br>└ `Internal Drive Converter.bat` | Makes internal SATA drives that are wrongly detected as removable be treated as internal, so they are no longer listed as removable (storahci only). | **Required** | Restart |
| [**`05_itunes-backup-setting`**](./05_itunes-backup-setting/README.en.md)<br>└ `iTunes Backup Setting.bat` | Turns the automatic iTunes backup that runs when you sync an iPhone on or off. | Not required | Next launch |
| [**`06_edge-remover`**](./06_edge-remover/README.en.md)<br>└ `Edge Remover.bat` | Removes Microsoft Edge together with its services, shortcuts and registry entries (you can choose to keep WebView2; cannot be undone). | **Required** | Immediate |
| [**`07_app-remover`**](./07_app-remover/README.en.md)<br>└ `App Remover.bat` | Removes the preinstalled apps you choose and keeps them from being installed for new users (there is no restore menu). | **Required** | Immediate |

## 🚀 How to Run

1. Open the folder that contains the script you want (if you do not use git, get it from "Release ZIPs" below).
2. Run the batch file (`.bat`).
   * 🛠 **Scripts that require admin rights**: right-click the file and choose **Run as administrator**.
   * 👤 **Scripts that do not require admin rights / auto-detect**: double-click to run.
3. Follow the numbers (or letters) shown in the on-screen menu.

## Display Language (Japanese / English)

The screens of every script are available in Japanese and English, so that people outside Japan can use them too.

* **Default**: Japanese if the Windows display language is Japanese, otherwise English.
* **Choose with an argument**: run with `-lang ja` or `-lang en` to use that language. Values other than `ja` and `en` are ignored and the default applies.
  * To pass an argument while running as administrator, run it from a Command Prompt opened as administrator, for example `"Edge Remover.bat" -lang en`, or create a shortcut whose target ends with the argument and choose **Run as administrator** on the shortcut.
* **What the language does not change**: the registry values written, the items removed, and the menu numbers and keys are the same in both languages.
* **Character encoding**: the screens are shown in UTF-8. When a script exits, it restores the Command Prompt code page to what it was before.

### Acceptance Criteria

1. **Run without arguments on Windows whose display language is Japanese**: the screens are in Japanese.
2. **Run without arguments on Windows whose display language is not Japanese**: the screens are in English.
3. **Run with `-lang en`**: the screens are in English regardless of the Windows display language. With `-lang ja`, they are in Japanese.
4. **Run with a value other than `ja` or `en`, such as `-lang fr`**: the screens use the same default language as in 1 and 2.
5. **Run from a Command Prompt and exit from the menu**: `chcp` shows the same value after exiting as before.
6. **Do the same operation in Japanese and in English**: the changes to the registry and files are the same.
7. **Run on English Windows (code page 437 and others)**: the screens are not garbled, and each tool meets its own acceptance criteria.

## Release ZIPs (GitHub Releases)

So that each tool can be obtained separately on PCs without git, and so that you can tell which version is installed on which PC, ZIPs are published on GitHub Releases for each version.

### Contents

| ZIP | Contents |
|:---|:---|
| `<folder>-<version>.zip` (7, one per tool) | The tool's folder (`.bat`, `README.md`, `README.en.md`; for 06 also `DOWNLOADS.txt`) and `LICENSE` |
| `windows-setting-script-<version>.zip` (all-in-one) | Folders 01–07, `README.md` and this file (`README.en.md`), and `LICENSE`. Development files such as `.github` are not included |

* The external binaries of `06_edge-remover` (`setup.exe` / `System.Data.SQLite.dll`) are not included (that would redistribute Microsoft binaries). To use it offline, prepare them with `Download Offline Files.bat` after extracting.
* The files in the ZIPs are byte-for-byte the same as those stored in the repository (`.bat` files are UTF-8, CRLF).

### How to Use

1. Download a ZIP from [Releases](../../releases).
2. **Before extracting**, right-click the ZIP file, open **Properties**, check **Security: Unblock**, and press **OK**. Otherwise, running an extracted `.bat` shows a warning that the publisher could not be verified.
3. Extract it and run the `.bat` in each folder as described in "How to Run".

### Creating a Release (for maintainers)

Pushing a tag in the form `vX.Y.Z` makes GitHub Actions (`.github/workflows/release.yml`) build the ZIPs and release notes and publish the release.

```
git tag v1.0.0
git push origin v1.0.0
```

* **Versioning**: bump X for changes that break the previous way of use, such as changed menu numbers or changed items to remove or modify; Y for new tools or features; Z for bug fixes.
* **Release notes**: in both Japanese and English, the list of files (each tool's description is taken from line 1 of `README.md` / `README.en.md` in its folder) and how to use them, followed by the commits since the previous tag (all commits for the first release).

### Acceptance Criteria

1. **Push a tag in the form `vX.Y.Z`**: a release titled with the tag name is created, with 8 ZIPs and release notes.
2. **Extract a per-tool ZIP**: it contains only `<folder>/` and `LICENSE`.
3. **Extract the all-in-one ZIP**: `windows-setting-script-<version>/` contains folders 01–07, `README.md`, `README.en.md` and `LICENSE`, and does not contain `.github`, `.gitignore` or `.gitattributes`.
4. **Release with the external binaries of 06 present in the working folder**: no ZIP contains `setup*.exe` or `System.Data.SQLite*.dll`.
5. **The `.bat` files and `DOWNLOADS.txt` in the ZIPs**: match, byte for byte, what is stored in the repository at the tag.
6. **Push a tag not in the form `vX.Y.Z` (`v1.0`, `v1.0.0-rc1`, and so on)**: no release is created, and the workflow fails.
7. **A release for the same tag already exists**: it is not recreated, and the workflow fails.
8. **A tool folder has no `README.md` or `README.en.md` at the tag**: no release is created, and the workflow fails.

## 🛠 Development Rules

* Save `.bat` files and `06_edge-remover/DOWNLOADS.txt` as UTF-8 (without BOM) with CRLF line endings.
  * With a BOM, cmd cannot read the command on line 1.
  * With LF-only line endings, cmd sometimes cannot find `goto` / `call` labels.
  * They are excluded from git's line-ending conversion (`.gitattributes`), so committing from any environment does not change them.
* Define every string shown on screen in both `:lang_ja` and `:lang_en` at the end of each `.bat`, using the same variable names. Do not use `!`, `^` or `"` in the strings (they are removed by delayed expansion or break the output).
* The English README (`README.en.md`) is a translation of the Japanese one. If they differ, the Japanese version is authoritative. When you change the Japanese version, update the English version in the same commit.
* Line 1 of each README has the form `# Name — summary` (the summary is used in the release notes).
* On every push and pull request, GitHub Actions (`.github/workflows/lint.yml`) checks the rules above.
  * Checks: no BOM, CRLF line endings, valid UTF-8, the same set of variables in `:lang_ja` and `:lang_en`, every message variable used is defined, every message variable defined is used, and no `!`, `^` or `"` in the strings.
  * The workflow fails if any check fails.

## ⚠️ Before You Use

* **Use at your own risk**: these scripts change the Windows registry and system settings directly. They may behave unexpectedly in some environments, so always back up important data before running them.
* **Check admin rights**: tools that change the system part of the registry (`HKLM`) fail and apply nothing when run without admin rights. Always use **Run as administrator** for them.

## 📝 License

This project is released under the [MIT License](./LICENSE).
