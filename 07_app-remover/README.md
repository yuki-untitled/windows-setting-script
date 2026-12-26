# App Remover — Windows 10 / 11 のプリインストールアプリの削除

日本語 | [English](./README.en.md)

## Issue

なし（Issue 未作成）

## 目的（Why）

Windows 10 / 11 には、使わないアプリが最初から入っている。「設定」から 1 つずつ消すと手間がかかり、後から作ったユーザーには同じアプリがまた入る。使わないアプリをまとめて選んで削除し、新しいユーザーにも入らないようにする。

> [!WARNING]
> **このツールに復元メニューは無い。** 戻すときは Microsoft Store から入れ直す。Microsoft Store で配布が終わったアプリは戻せないことがある。

## 実現内容（What）

### 使用方法

1. `App Remover.bat` を右クリックし、「管理者として実行」を選ぶ。
2. メインメニューで番号を入力して `Enter` を押す。
   * **`1`**：一覧から選んで削除する
   * **`2`**：おすすめをまとめて削除する
   * **`3`**：終了する
3. 削除するアプリの名前が一覧で表示される。確認に `Y` で答えると削除を始める。`Y` 以外ならメインメニューに戻る。
4. アプリごとの結果（成功 / 失敗）と件数が表示される。`Enter` を押すとメインメニューに戻る。

### 一覧から選んで削除する（`1`）

* 下の「削除候補」のうち、この PC にあるアプリだけを、番号・アプリ名・おすすめの印を付けて表示する。「この PC にある」とは、いずれかのユーザーにインストールされているか、新しいユーザーに配られる設定になっていることを指す。
* 番号はカンマか空白で区切って複数指定できる。範囲は `3-7` のように指定する。
* 何も入力せず `Enter` を押すと、メインメニューに戻る。
* 一覧に無い番号や、数字・範囲でない文字が 1 つでも含まれる場合は、エラーを表示して入力し直す（何も削除しない）。

### おすすめをまとめて削除する（`2`）

削除候補のうち「おすすめ」に ✔ があり、この PC にあるアプリをすべて削除する。

### 削除の範囲

選んだアプリを、次の両方から削除する。

* 今ある全ユーザー
* 新しく作るユーザーに配られるアプリの登録

### 削除候補

| アプリ | パッケージ名 | おすすめ |
|:---|:---|:---:|
| ニュース | `Microsoft.BingNews` | ✔ |
| 天気 | `Microsoft.BingWeather` | ✔ |
| Bing 検索 | `Microsoft.BingSearch` | ✔ |
| ファイナンス | `Microsoft.BingFinance` | ✔ |
| スポーツ | `Microsoft.BingSports` | ✔ |
| Solitaire Collection | `Microsoft.MicrosoftSolitaireCollection` | ✔ |
| Clipchamp | `Clipchamp.Clipchamp` | ✔ |
| ヒント | `Microsoft.Getstarted` | ✔ |
| 問い合わせ | `Microsoft.GetHelp` | |
| フィードバック Hub | `Microsoft.WindowsFeedbackHub` | ✔ |
| マップ | `Microsoft.WindowsMaps` | ✔ |
| People | `Microsoft.People` | ✔ |
| 映画 & テレビ | `Microsoft.ZuneVideo` | |
| Microsoft 365（Office のハブ） | `Microsoft.MicrosoftOfficeHub` | ✔ |
| OneNote for Windows 10 | `Microsoft.Office.OneNote` | |
| Skype | `Microsoft.SkypeApp` | ✔ |
| Microsoft To Do | `Microsoft.Todos` | |
| Power Automate | `Microsoft.PowerAutomateDesktop` | ✔ |
| Microsoft Family | `MicrosoftCorporationII.MicrosoftFamily` | ✔ |
| Teams | `MSTeams`、`MicrosoftTeams` | |
| Outlook（新しい版） | `Microsoft.OutlookForWindows` | |
| メールとカレンダー | `microsoft.windowscommunicationsapps` | |
| クロック | `Microsoft.WindowsAlarms` | |
| 付箋 | `Microsoft.MicrosoftStickyNotes` | |
| ボイス レコーダー | `Microsoft.WindowsSoundRecorder` | |
| Copilot | `Microsoft.Copilot`、`Microsoft.Windows.Ai.Copilot.Provider` | ✔ |
| Cortana | `Microsoft.549981C3F5F10` | ✔ |
| Mixed Reality ポータル | `Microsoft.MixedReality.Portal` | ✔ |
| 3D ビューアー | `Microsoft.Microsoft3DViewer` | ✔ |
| ペイント 3D | `Microsoft.MSPaint` | ✔ |
| 3D Builder | `Microsoft.3DBuilder` | ✔ |
| Print 3D | `Microsoft.Print3D` | ✔ |
| モバイル通信プラン | `Microsoft.OneConnect` | ✔ |
| Microsoft メッセージング | `Microsoft.Messaging` | ✔ |
| Microsoft Pay | `Microsoft.Wallet` | ✔ |
| Dev Home | `Microsoft.Windows.DevHome` | ✔ |
| スマートフォン連携 | `Microsoft.YourPhone` | |
| Xbox（アプリとゲームバー） | `Microsoft.GamingApp`、`Microsoft.XboxApp`、`Microsoft.XboxGamingOverlay`、`Microsoft.XboxGameOverlay`、`Microsoft.XboxSpeechToTextOverlay`、`Microsoft.Xbox.TCUI` | |
| Spotify | `*.SpotifyMusic` | |
| TikTok | `*.TikTok` | |
| LinkedIn | `*.LinkedInforWindows` | |
| Disney+ | `Disney.37853FC22B2CE` | |
| Prime Video | `AmazonVideo.PrimeVideo` | |
| Netflix | `*.Netflix` | |
| Facebook / Instagram | `Facebook.*` | |
| WhatsApp | `*.WhatsAppDesktop` | |
| Candy Crush などの King 製ゲーム | `king.com.*` | ✔ |

* `*` は任意の文字列を表す。
* 1 行に複数のパッケージ名があるアプリは、一覧でも 1 項目にまとめ、この PC にあるパッケージをすべて削除する。
* Xbox を削除すると、ゲームの起動時や `Win + G` で「ms-gamingoverlay」を開くアプリを探す画面が出ることがある。
* 付箋を削除すると、Microsoft アカウントに同期していないメモは失われることがある。

### 削除しないもの

「削除候補」の表に無いアプリは、表示も削除もしない。たとえば Microsoft Store、電卓、フォト、メモ帳、ペイント、カメラ、ターミナル、Snipping Tool、メディア プレーヤー、アプリ インストーラー（winget）、Xbox Identity Provider、各種ランタイム（.NET、VCLibs、WebView2）は残る。

Microsoft Edge の削除は [06_edge-remover](../06_edge-remover/README.md) を使う。

## 受入基準

1. **管理者権限なしで実行**：エラーを表示して終了する。
2. **メインメニューで `1`〜`3` 以外を入力**：エラーを表示し、メインメニューに戻る。
3. **`1` を選ぶ**：「削除候補」の表にあり、この PC にあるアプリだけが表示される。
4. **一覧で `1,3 5-7` と入力**：1・3・5・6・7 番が確認画面に表示される。
5. **一覧で存在しない番号や `a` を含む入力**：エラーを表示して入力し直しになり、何も削除されない。
6. **確認で `Y` 以外を答える**：何も削除せずにメインメニューに戻る。
7. **確認で `Y` を答える**：選んだアプリが、全ユーザーと新しいユーザー向けの登録の両方から無くなる。
8. **削除後に新しいユーザーを作ってサインイン**：削除したアプリがインストールされていない。
9. **一部のアプリの削除に失敗する**：そのアプリを「失敗」と表示し、残りのアプリの削除を続ける。最後に成功と失敗の件数を表示する。
10. **対象のアプリが 1 つも無い状態で `1` か `2` を選ぶ**：対象が無い旨を表示し、メインメニューに戻る。
11. **どの操作をした場合も**：「削除候補」の表に無いパッケージは削除されない。
12. **アプリの一覧を取得できない**：理由を表示し、何も削除せずにメインメニューに戻る。

## 制約・関連機能

* **対象 OS**：Windows 10（バージョン 22H2）と Windows 11。
* **管理者権限が必須**：自動での昇格はしない。
* **表示言語**：画面は日本語と英語に対応し、`-lang ja|en` で指定できる（[表示言語](../README.md#表示言語日本語--english)）。アプリ名も表示言語に合わせる。
* **再インストール**：Windows の大型アップデート、Microsoft Store、Windows の機能によって、削除したアプリが再び入ることがある。
* **対象外**：スタートメニューにピン留めだけされていて未インストールのアプリ、PC メーカー製のソフト、OneDrive などのストアアプリでないプログラム。
* **ネットワーク**：接続は不要。

## 変更理由

* 2026-12-26：使わないプリインストールアプリをまとめて削除し、新しいユーザーにも入らないようにするため、新規に追加した。
* 2026-12-26：使わない人がいるアプリとして、クロック・付箋・ボイス レコーダーを削除候補に追加した（おすすめには含めない）。
