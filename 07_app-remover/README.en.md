# App Remover — Remove preinstalled apps from Windows 10 / 11

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no Issue filed)

## Why

Windows 10 / 11 come with apps you may never use. Removing them one by one in Settings is tedious, and users created later get the same apps again. This tool removes the apps you do not use in one go and keeps them from being installed for new users.

> [!WARNING]
> **This tool has no restore menu.** Reinstall apps from Microsoft Store. Apps that are no longer distributed there may not be recoverable.

## What

### How to use

1. Right-click `App Remover.bat` and choose **Run as administrator**.
2. In the main menu, enter a number and press `Enter`.
   * **`1`**: Choose apps from a list and remove them
   * **`2`**: Remove all recommended apps
   * **`3`**: Exit
3. The names of the apps to be removed are listed. Answer `Y` to start. Any other answer returns to the main menu.
4. The result (success / failure) for each app and the counts are shown. Press `Enter` to return to the main menu.

### Choose from a list (`1`)

* Only the apps in "Removal candidates" that are present on this PC are listed, with a number, a name and a recommendation mark. "Present" means installed for any user, or set to be provided to new users.
* Separate multiple numbers with commas or spaces. Use `3-7` for a range.
* Press `Enter` without typing anything to return to the main menu.
* If the input contains a number that is not listed, or anything that is not a number or range, an error is shown and you are asked again (nothing is removed).

### Remove all recommended apps (`2`)

Removes every candidate marked ✔ in "Recommended" that is present on this PC.

### Scope of removal

The selected apps are removed from both of the following.

* All existing users
* The registration of apps provided to new users

### Removal candidates

| App | Package name | Recommended |
|:---|:---|:---:|
| News | `Microsoft.BingNews` | ✔ |
| Weather | `Microsoft.BingWeather` | ✔ |
| Bing Search | `Microsoft.BingSearch` | ✔ |
| Money | `Microsoft.BingFinance` | ✔ |
| Sports | `Microsoft.BingSports` | ✔ |
| Solitaire Collection | `Microsoft.MicrosoftSolitaireCollection` | ✔ |
| Clipchamp | `Clipchamp.Clipchamp` | ✔ |
| Tips | `Microsoft.Getstarted` | ✔ |
| Get Help | `Microsoft.GetHelp` | |
| Feedback Hub | `Microsoft.WindowsFeedbackHub` | ✔ |
| Maps | `Microsoft.WindowsMaps` | ✔ |
| People | `Microsoft.People` | ✔ |
| Movies & TV | `Microsoft.ZuneVideo` | |
| Microsoft 365 (Office hub) | `Microsoft.MicrosoftOfficeHub` | ✔ |
| OneNote for Windows 10 | `Microsoft.Office.OneNote` | |
| Skype | `Microsoft.SkypeApp` | ✔ |
| Microsoft To Do | `Microsoft.Todos` | |
| Power Automate | `Microsoft.PowerAutomateDesktop` | ✔ |
| Microsoft Family | `MicrosoftCorporationII.MicrosoftFamily` | ✔ |
| Teams | `MSTeams`, `MicrosoftTeams` | |
| Outlook (new) | `Microsoft.OutlookForWindows` | |
| Mail and Calendar | `microsoft.windowscommunicationsapps` | |
| Clock | `Microsoft.WindowsAlarms` | |
| Sticky Notes | `Microsoft.MicrosoftStickyNotes` | |
| Sound Recorder | `Microsoft.WindowsSoundRecorder` | |
| Copilot | `Microsoft.Copilot`, `Microsoft.Windows.Ai.Copilot.Provider` | ✔ |
| Cortana | `Microsoft.549981C3F5F10` | ✔ |
| Mixed Reality Portal | `Microsoft.MixedReality.Portal` | ✔ |
| 3D Viewer | `Microsoft.Microsoft3DViewer` | ✔ |
| Paint 3D | `Microsoft.MSPaint` | ✔ |
| 3D Builder | `Microsoft.3DBuilder` | ✔ |
| Print 3D | `Microsoft.Print3D` | ✔ |
| Mobile Plans | `Microsoft.OneConnect` | ✔ |
| Microsoft Messaging | `Microsoft.Messaging` | ✔ |
| Microsoft Pay | `Microsoft.Wallet` | ✔ |
| Dev Home | `Microsoft.Windows.DevHome` | ✔ |
| Phone Link | `Microsoft.YourPhone` | |
| Xbox (app and Game Bar) | `Microsoft.GamingApp`, `Microsoft.XboxApp`, `Microsoft.XboxGamingOverlay`, `Microsoft.XboxGameOverlay`, `Microsoft.XboxSpeechToTextOverlay`, `Microsoft.Xbox.TCUI` | |
| Spotify | `*.SpotifyMusic` | |
| TikTok | `*.TikTok` | |
| LinkedIn | `*.LinkedInforWindows` | |
| Disney+ | `Disney.37853FC22B2CE` | |
| Prime Video | `AmazonVideo.PrimeVideo` | |
| Netflix | `*.Netflix` | |
| Facebook / Instagram | `Facebook.*` | |
| WhatsApp | `*.WhatsAppDesktop` | |
| Candy Crush and other King games | `king.com.*` | ✔ |

* `*` stands for any string.
* An app with several package names on one row is listed as one item, and all of its packages present on this PC are removed.
* After removing Xbox, launching a game or pressing `Win + G` may show a prompt to find an app for "ms-gamingoverlay".
* Removing Sticky Notes may lose notes that are not synced to a Microsoft account.

### What is not removed

Apps not listed in "Removal candidates" are neither shown nor removed. For example, Microsoft Store, Calculator, Photos, Notepad, Paint, Camera, Terminal, Snipping Tool, Media Player, App Installer (winget), Xbox Identity Provider and runtimes (.NET, VCLibs, WebView2) remain.

To remove Microsoft Edge, use [06_edge-remover](../06_edge-remover/README.en.md).

## Acceptance criteria

1. **Run without admin rights**: an error is shown and the script exits.
2. **Enter something other than `1`–`3` in the main menu**: an error is shown and the main menu is shown again.
3. **Choose `1`**: only apps that are in "Removal candidates" and present on this PC are listed.
4. **Enter `1,3 5-7` in the list**: items 1, 3, 5, 6 and 7 are shown on the confirmation screen.
5. **Enter a number that does not exist, or input containing `a`**: an error is shown, you are asked again, and nothing is removed.
6. **Answer something other than `Y` to the confirmation**: nothing is removed and the main menu is shown again.
7. **Answer `Y` to the confirmation**: the selected apps are gone from all users and from the registration for new users.
8. **Create a new user and sign in after removal**: the removed apps are not installed.
9. **Removing some apps fails**: those apps are shown as failed and removal continues with the rest. The success and failure counts are shown at the end.
10. **Choose `1` or `2` when there are no target apps**: a message says so and the main menu is shown again.
11. **Whatever you do**: packages not listed in "Removal candidates" are not removed.
12. **The list of apps cannot be obtained**: the reason is shown, nothing is removed and the main menu is shown again.

## Constraints and related features

* **Supported OS**: Windows 10 (version 22H2) and Windows 11.
* **Admin rights are required**: there is no automatic elevation.
* **Display language**: the screens are available in Japanese and English and can be chosen with `-lang ja|en` ([Display Language](../README.en.md#display-language-japanese--english)). App names follow the display language.
* **Reinstallation**: removed apps may come back through major Windows updates, Microsoft Store or Windows features.
* **Out of scope**: apps that are only pinned to the Start menu and not installed, PC vendor software, and programs that are not Store apps such as OneDrive.
* **Network**: no connection is needed.

## Change history

* 2026-12-26: Added to remove unused preinstalled apps in one go and keep them from being installed for new users.
* 2026-12-26: Added Clock, Sticky Notes and Sound Recorder to the removal candidates, as some people do not use them (not recommended by default).
