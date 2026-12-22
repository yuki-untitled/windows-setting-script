# Edge Remover — Microsoft Edge（Chromium 版・AppX 版）と関連データの削除

日本語 | [English](./README.en.md)

## Issue

なし（Issue 未作成）

## 目的（Why）

Windows の「アプリと機能」からは、Microsoft Edge をアンインストールできない。使わない Edge を、更新サービス・ショートカット・レジストリなどの残りと合わせて削除できるようにする。WebView2 ランタイムに依存するアプリがあるため、WebView2 を残すかどうかを選べるようにする。

> [!WARNING]
> **削除は元に戻せない（復元メニューは無い）。** Edge を削除すると、Windows Update が失敗し続けることがある。**先に Edge をインストールした状態で Windows Update をすべて適用し、その後で削除すること。**

## 実現内容（What）

### 使用方法

1. `Edge Remover.bat` を右クリックし、「管理者として実行」を選ぶ。
2. 番号を入力して `Enter` を押す。
   * **`1`**：Edge を削除する（AppX 版も含む / WebView2 は残す）
   * **`2`**：Edge と WebView2 を削除する（AppX 版も含む）
   * **`3`**：AppX 版 Edge のみ削除する（Chromium 版 Edge と WebView2 は残す）。Chromium 版 Edge を削除した後に残った AppX を消すときに使う
   * **`4`**：終了する
3. 確認メッセージに `Y` で答えると、削除を始める。`Y` 以外ならメニューに戻る。
4. 完了するとメニューに戻る。タスクバーのピン留めは、エクスプローラーを再起動すると消える。

### モード別の削除対象

| 削除対象 | `1` Edge（AppX 含む） | `2` Edge＋WebView2（AppX 含む） | `3` AppX のみ |
|:---|:---:|:---:|:---:|
| Edge 本体（`Microsoft\Edge`） | ✔ | ✔ | |
| AppX 版 Edge パッケージ（全ユーザー）と、その残りのレジストリ・`SystemApps` / `WindowsApps` 内のフォルダ | ✔ | ✔ | ✔ |
| Edge Update（サービス `edgeupdate` / `edgeupdatem` / `microsoftedgeelevationservice`、タスク `\MicrosoftEdge*`、`EdgeUpdate` フォルダ） | ✔ | ✔ | |
| 全ユーザーのデスクトップ・スタートメニュー・タスクバーの Edge ショートカット | ✔ | ✔ | |
| Edge 関連のレジストリ（HKLM と各ユーザー。`microsoft-edge:` プロトコルの関連付けを含む） | ✔ | ✔ | |
| `System32\MicrosoftEdge*.exe` | ✔ | ✔ | |
| `EdgeCore`（エンジン本体） | 使用中の WebView2 のバージョン以外 | すべて | |
| WebView2 ランタイム（システム全体用と、実行したアカウントのユーザー単位インストール） | | ✔ | |

* **AppX 版 Edge** とは、Windows にアプリパッケージとして登録されている Edge のこと（`*microsoftedge*` に一致するパッケージ。旧 EdgeHTML 版 Edge の `Microsoft.MicrosoftEdge`、Chromium 版 Edge が登録する `Microsoft.MicrosoftEdge.Stable` など）。Windows が削除不可として登録しているため、通常の方法では削除できない。
* `1` では、WebView2 の登録情報（`EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}`）を残す。使用中の WebView2 のバージョンが判別できない場合は、WebView2 を壊さないよう `EdgeCore` を 1 つも削除しない。
* `1` を実行すると Edge Update も消えるため、残した WebView2 は自動更新されなくなる。
* サインインしていないユーザーのレジストリ（`NTUSER.DAT` / `UsrClass.dat`）は、掃除のあいだだけ読み込み、終わったら解放する。

#### WebView2 が必要なアプリの例（`2` を選ぶと動かなくなる）

Windows メール、Microsoft フォト（編集機能）、Xbox アプリ、PowerToys のエクスプローラー アドオン、Roblox、Quicken、Eclipse IDE、Tauri 製アプリ（OmniGet、Readest など）

### 必要なファイルの取得

削除には、Edge のアンインストーラ `setup.exe`（`1` と `2` だけで使う）と `System.Data.SQLite.dll` を使う。どちらも CPU アーキテクチャ（x64 / x86）に合ったファイルを、次の順に探す。

1. スクリプトと同じフォルダ
2. `%TEMP%`
3. どちらにも無ければ、[ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge) のコミット `79146734` から `%TEMP%` へダウンロードする

* どこで見つけたファイルも SHA256 を照合し、値が一致しないファイルは使わない。1・2 で一致するものが無ければ 3 に進む。ダウンロードしたファイルも一致しない場合は、そのファイルを削除して中止する。
* ダウンロードしたファイルは `%TEMP%` に残し、次回の実行で使う。
* ネットワークにつながっていないときは、ダウンロードせずに中止する。
* オフラインで使う場合は、下表のファイルをスクリプトと同じフォルダに置いておく（下の「オフライン用ファイルの事前ダウンロード」、または [DOWNLOADS.txt](./DOWNLOADS.txt) の手順）。これらのファイルはリポジトリに含めない（`.gitignore` で除外している）。

| ファイル | SHA256 |
|:---|:---|
| `setup.x64.exe` | `0950336e0d633eb645e0cf66780d2102a182caa184264d4f62146fe229f636e7` |
| `setup.x86.exe` | `97935c67fe17c388cff6c498b565130f9262ea9518150303fff08576c67cfd9d` |
| `System.Data.SQLite.x64.dll` | `1b3742c5bd1b3051ae396c6e62d1037565ca0cbbedb35b460f7d10a70c30376f` |
| `System.Data.SQLite.x86.dll` | `845f7cbae72cf0a09a7f8740029ea9a15cb3a51c0b883b67b6ff1fc15fb26729` |

### オフライン用ファイルの事前ダウンロード

`Download Offline Files.bat` は、ネットにつながる PC で上の表のファイルを `Edge Remover.bat` と同じフォルダへダウンロードする。このフォルダごとコピーすれば、オフラインの PC で `Edge Remover.bat` を実行できる。

1. `Download Offline Files.bat` をダブルクリックして実行する（管理者権限は不要）。
2. オフラインで使う PC に合わせて、番号を選ぶ。
   * **`1`**：64bit 用（`setup.x64.exe` / `System.Data.SQLite.x64.dll`）
   * **`2`**：32bit 用（`setup.x86.exe` / `System.Data.SQLite.x86.dll`）
   * **`3`**：64bit 用と 32bit 用の両方
   * **`4`**：終了する
3. ファイルごとの結果が表示される。
   * **`OK`**：ダウンロードし、SHA256 が一致した
   * **`SKIP`**：SHA256 が一致するファイルがすでにあるため、ダウンロードしなかった
   * **`FAILED`**：ダウンロードできなかった、または SHA256 が一致しなかった（ファイルは残さない）

### upstream への追従

このツールは upstream の特定のコミット（`79146734`）に固定していて、upstream が更新されても自動では取り込まない。管理者権限で動くツールに、誰も確認していないコードやバイナリが入るのを防ぐため。そのかわり、更新が出たことは GitHub Actions（`.github/workflows/upstream-check.yml`）で検知し、Issue で知らせる。

* **確認のタイミング**：毎週月曜 9:00（日本時間）。Actions の画面から手動でも実行できる。
* **Issue を立てる条件**：固定コミットより後に、upstream の `main` で `Batch/` か `_Source/` 配下のファイルが変更されたとき。それ以外（README など）だけの変更では立てない。
* **Issue に書く内容**：差分ページへのリンク、変わったファイルとコミットの一覧、upstream 最新版の 4 ファイルの SHA256（今の値から変わったか、ファイルが無くなっていないか）、取り込み作業のチェックリスト。
* **取り込むときの作業**：upstream の差分を `Edge Remover.bat` に移植し、固定コミットと SHA256 を 4 か所（`Edge Remover.bat`・`Download Offline Files.bat`・`DOWNLOADS.txt`・この README）で、固定コミットを英語版の README（`README.en.md`）でも更新して、VM などで動作を確かめる。

## 受入基準

### `Edge Remover.bat`

1. **管理者権限なしで実行**：エラーを表示して終了する。
2. **x64 / x86 以外の環境で実行**：エラーを表示して終了する。
3. **メニューで `1`〜`4` 以外を入力**：エラーを表示し、メニューに戻る。
4. **確認で `Y` 以外を答える**：何も削除せずにメニューに戻る。
5. **各モードを実行**：「モード別の削除対象」の表で ✔ の付いた対象だけを削除する。
6. **`1` を実行した後**：WebView2 の `EdgeCore\<使用中のバージョン>` フォルダと `EdgeUpdate\Clients\{F3017226-...}` キーが残っている。
7. **必要なファイルの SHA256 が一致しない、またはダウンロードできない**：削除を始める前に理由を表示して中止し、メニューに戻る。
8. **`-debug` を付けずに実行**：スクリプトのフォルダにログファイルが作られない。
9. **`-debug` を付けて実行**：スクリプトと同じフォルダの `Edge Remover_dbg.log` に詳細ログ（Edge アンインストーラのログを含む）が書き出される。
10. **実行が終わった後**：このツールが読み込んだユーザーのレジストリハイブが `HKU` に残っていない。
11. **実行が終わった後**：スクリプトのフォルダにも `%TEMP%` にも、一時リンク `System.Data.SQLite.dll` が残っていない。
12. **`-debug -lang en` または `-lang en -debug` を付けて実行**：どちらも英語で表示し、9 と同じログを書き出す。

### `Download Offline Files.bat`

1. **番号を選ぶ**：選んだアーキテクチャのファイルだけを、スクリプトと同じフォルダへ保存する。
2. **SHA256 が一致するファイルがすでにある**：ダウンロードせずに `SKIP` と表示する。
3. **ダウンロードに失敗、または SHA256 が一致しない**：`FAILED` と表示し、そのファイル（途中まで書き込んだものを含む）をフォルダに残さない。
4. **すべて `OK` か `SKIP`**：成功を表示する。1 つでも `FAILED` があれば、件数付きの警告を表示する。どちらの場合もメニューに戻る。
5. **`1`〜`4` 以外を入力、または 2 周目以降に何も入力せず `Enter`**：エラーを表示してメニューに戻り、前回選んだ操作は実行しない。

### upstream の更新検知（`.github/workflows/upstream-check.yml`）

1. **固定コミットが upstream の `main` と同じ**：Issue を立てずに正常終了する。
2. **固定コミット以降に `Batch/` か `_Source/` が変わった**：ラベル `upstream-update` を付けて Issue を立てる。
3. **固定コミット以降の変更が `Batch/`・`_Source/` 以外だけ**：Issue を立てずに正常終了する。
4. **`upstream-update` の Issue が開いている状態で、upstream がさらに進んだ**：新しい Issue は作らず、開いている Issue のタイトルと本文を最新の内容に書き換え、その旨をコメントする。
5. **開いている Issue がすでに同じ upstream コミットを扱っている**：何も変更しない。
6. **開いている Issue が無く、同じタイトルの Issue が閉じられている**：何もしない（対応しないと判断済みとみなす）。タイトルは、更新の Issue では upstream のコミットごとに、固定コミットが見つからない Issue では固定コミットごとに決まる。そのため、どちらの Issue も、閉じた後に同じ状況のまま再び立つことはない。
7. **固定コミットが upstream で見つからない**（リポジトリの削除や履歴の書き換え）：比較できなかった旨の Issue を立てる。
8. **固定コミットか SHA256 が 4 か所でそろっていない、または `README.en.md` に固定コミットが無い**：ワークフローを失敗させる。

## 制約・関連機能

### 前提条件と制約

* 画面は日本語と英語に対応する（[表示言語](../README.md#表示言語日本語--english)）。受入基準に書いた画面の文言は、日本語で表示したときのもの。
* **管理者権限が必須**：自動での昇格はしない。
* **引数**：`-debug`（詳細ログを書き出す）と `-lang ja|en`（表示言語）を、順不同で指定できる。
* **対応アーキテクチャ**：x64 / x86 のみ。ARM64 などには対応しない。
* **AppX のユーザー単位の後処理**：対象は、実行したアカウントと SYSTEM。別の管理者アカウントの資格情報で昇格した場合、元のユーザーの分は全ユーザー一括での削除だけになる。
* **GitHub Actions の定期実行**：GitHub は、60 日間動きのない公開リポジトリでは定期実行を止める。止まったら、Actions の画面から有効に戻す。

### 出典

[ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge)（CC0 1.0）の `Batch/Both.bat`・`Edge.bat`・`Edge-Appx.bat`（コミット `79146734`）をもとに、1 本のメニュー式スクリプトにまとめ直したもの。

## 変更理由

* 2026-12-22：upstream の Batch 3 本を、WebView2 を残すかどうかを選べる 1 本に統合して追加した。管理者権限の扱いとログはリポジトリの方針に合わせ、読み込んだユーザーハイブを解放しない upstream の不具合を直した。
* 2026-12-22：オフラインの PC でも使えるよう、`Download Offline Files.bat` と `DOWNLOADS.txt` を追加した。
* 2026-12-22：固定コミットを保ったまま upstream の更新に気づけるよう、GitHub Actions による更新検知を追加した。
* 2026-12-22：仕様の書式をリポジトリ内で統一し、実装手順（How）の記述を除いた。
* 2026-12-22：固定コミットが見つからない旨の Issue を閉じても、翌週また同じ Issue が立っていたため、閉じた Issue をタイトルの完全一致で判定するようにした（upstream の更新検知の受入基準 6）。
* 2026-12-22：日本以外の利用者も使えるよう、画面を日本語と英語に対応させ、英語版の README（`README.en.md`）を追加した。
