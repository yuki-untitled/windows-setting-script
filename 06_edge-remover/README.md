# Edge Remover

Microsoft Edge（Chromium 版・AppX 版）を、関連サービス・タスク・ショートカット・レジストリ・残存フォルダごと削除するツールです。Windows の「アプリと機能」からは Edge をアンインストールできないため、Edge 付属のアンインストーラを強制モードで実行し、残骸まで掃除します。

WebView2 ランタイムを残すかどうかを選べます。WebView2 に依存するアプリを壊さずに Edge だけを消したい場合は `1` を選んでください。

> [!WARNING]
> **削除は元に戻せません（復元メニューはありません）。** Edge を削除すると Windows Update が失敗し続ける場合があります。**先に Edge をインストールした状態で Windows Update をすべて適用し、その後で削除してください。**

## 🚀 使用方法

1. `Edge Remover.bat` を右クリックし、**「管理者として実行」** を選択します。
2. メニューが表示されたら、目的の番号を入力して `Enter` を押します。
   * **`1`** : Edge を削除する（AppX 版も含む / WebView2 は残す）
   * **`2`** : Edge と WebView2 を削除する（AppX 版も含む）
   * **`3`** : AppX 版 Edge のみ削除する（Chromium 版 Edge と WebView2 は残す）。Chromium 版 Edge を削除した後に残った AppX の掃除に使います
   * **`4`** : 終了する
3. 確認メッセージに `Y` で答えると削除を開始します。`Y` 以外ならメニューに戻ります。
4. 完了後、メニューに戻ります。タスクバーのピン留めは、エクスプローラーの再起動後に消えます。

## 🗑 モード別の削除対象

| 削除対象 | `1` Edge（AppX 含む） | `2` Edge＋WebView2（AppX 含む） | `3` AppX のみ |
|:---|:---:|:---:|:---:|
| Edge 本体（`Microsoft\Edge`） | ✔ | ✔ | |
| AppX 版 Edge パッケージ（全ユーザー）と、その残存レジストリ・`SystemApps` / `WindowsApps` 内のフォルダ | ✔ | ✔ | ✔ |
| Edge Update（サービス `edgeupdate` / `edgeupdatem` / `microsoftedgeelevationservice`、タスク `\MicrosoftEdge*`、`EdgeUpdate` フォルダ） | ✔ | ✔ | |
| 全ユーザーのデスクトップ・スタートメニュー・タスクバーの Edge ショートカット | ✔ | ✔ | |
| Edge 関連レジストリ（HKLM と各ユーザー。`microsoft-edge:` プロトコル関連付けを含む） | ✔ | ✔ | |
| `System32\MicrosoftEdge*.exe` | ✔ | ✔ | |
| `EdgeCore`（エンジン本体） | 使用中の WebView2 のバージョン以外 | すべて | |
| WebView2 ランタイム（システム全体用と、実行したアカウントのユーザー単位インストール） | | ✔ | |

* **AppX 版 Edge** とは、Windows にアプリパッケージとして登録されている Edge です（`*microsoftedge*` に一致するパッケージ。旧 EdgeHTML 版 Edge の `Microsoft.MicrosoftEdge`、Chromium 版 Edge が登録する `Microsoft.MicrosoftEdge.Stable` など）。Windows が削除不可として登録しているため、通常の方法では削除できません。
* `1` では WebView2 の登録情報（`EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}`）を残します。使用中の WebView2 のバージョンが判別できない場合、`EdgeCore` は 1 つも削除しません（WebView2 を壊さないため）。
* `1` を実行すると Edge Update も消えるため、残した WebView2 は自動更新されなくなります。
* サインインしていないユーザーのレジストリ（`NTUSER.DAT` / `UsrClass.dat`）は、掃除のために一時的に読み込み、処理後に解放します。

### WebView2 が必要なアプリの例（`2` を選ぶと動かなくなります）

Windows メール、Microsoft フォト（編集機能）、Xbox アプリ、PowerToys のエクスプローラー アドオン、Roblox、Quicken、Eclipse IDE、Tauri 製アプリ（OmniGet、Readest など）

## 📦 必要なファイルの取得

削除には、Edge のアンインストーラ `setup.exe`（`1` と `2` だけで使用）と `System.Data.SQLite.dll` を使います。どちらも CPU アーキテクチャ（x64 / x86）に合ったファイルを、次の順に探します。

1. スクリプトと同じフォルダ
2. `%TEMP%`
3. どちらにも無い場合は、[ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge) のコミット `79146734` から `%TEMP%` へダウンロード

* どこで見つけたファイルも SHA256 を照合し、値が一致しないファイルは使いません。1・2 で一致しなければ 3 に進みます。ダウンロードしたファイルも一致しない場合は、そのファイルを削除して中止します。
* ダウンロードしたファイルは `%TEMP%` に残し、次回の実行で再利用します。
* ネットワークにつながっていないときは、ダウンロードせずに中止します。オフラインで使う場合は、下表のファイルを upstream の `_Source/` からスクリプトと同じフォルダにコピーしておいてください。これらのファイルはリポジトリに含めません（`.gitignore` で除外しています）。ダウンロード先の URL と準備の手順は [DOWNLOADS.txt](./DOWNLOADS.txt) にまとめてあります。

| ファイル | SHA256 |
|:---|:---|
| `setup.x64.exe` | `0950336e0d633eb645e0cf66780d2102a182caa184264d4f62146fe229f636e7` |
| `setup.x86.exe` | `97935c67fe17c388cff6c498b565130f9262ea9518150303fff08576c67cfd9d` |
| `System.Data.SQLite.x64.dll` | `1b3742c5bd1b3051ae396c6e62d1037565ca0cbbedb35b460f7d10a70c30376f` |
| `System.Data.SQLite.x86.dll` | `845f7cbae72cf0a09a7f8740029ea9a15cb3a51c0b883b67b6ff1fc15fb26729` |

### オフライン用ファイルの事前ダウンロード（`Download Offline Files.bat`）

ネットにつながる PC で、上の表のファイルを `Edge Remover.bat` と同じフォルダへまとめてダウンロードするツールです。できたフォルダをコピーすれば、オフラインの PC で `Edge Remover.bat` を実行できます。

1. `Download Offline Files.bat` をダブルクリックして実行します（管理者権限は不要です）。
2. オフラインで使う PC に合わせて、番号を選びます。
   * **`1`** : 64bit 用（`setup.x64.exe` / `System.Data.SQLite.x64.dll`）
   * **`2`** : 32bit 用（`setup.x86.exe` / `System.Data.SQLite.x86.dll`）
   * **`3`** : 64bit 用と 32bit 用の両方
   * **`4`** : 終了
3. ファイルごとの結果が表示されます。
   * **`OK`** : ダウンロードして、SHA256 が一致した
   * **`SKIP`** : SHA256 が一致するファイルがすでにあるので、ダウンロードしなかった
   * **`FAILED`** : ダウンロードできなかった、または SHA256 が一致しなかった（ファイルは残さない）

## 🔄 upstream への追従

このツールは、upstream の特定のコミット（`79146734`）に固定しています。upstream が更新されても、自動では取り込みません。管理者権限で動くツールに、誰も確認していないコードやバイナリが入るのを防ぐためです。そのかわり、更新が出たことは GitHub Actions（`.github/workflows/upstream-check.yml`）で自動的に検知します。

* **確認のタイミング**：毎週月曜 9:00（日本時間）。Actions の画面から手動でも実行できます。
* **Issue を立てる条件**：固定コミットより後に、upstream の `main` で `Batch/` か `_Source/` 配下のファイルが変更されたとき。それ以外の変更（README など）だけなら、Issue は立てません。
* **Issue に書く内容**：差分ページへのリンク、変わったファイルとコミットの一覧、upstream 最新版の 4 ファイルの SHA256（今の値と比べて変わったかどうか、ファイルが無くなっていないか）、取り込み作業のチェックリスト。
* **Issue の重複防止**：ラベル `upstream-update` の付いた Issue が開いていれば、新しい Issue は作らず、その Issue を最新の内容に書き換えます。同じ upstream コミットの Issue が閉じられている（取り込まないと判断済み）場合は、何もしません。
* **固定コミットが upstream で見つからない場合**（リポジトリの削除や履歴の書き換え）：その旨を書いた Issue を立てます。
* **書いた値の食い違い**：固定コミットや SHA256 が、`Edge Remover.bat`・`Download Offline Files.bat`・`DOWNLOADS.txt`・この README の間でそろっていないときは、ワークフローを失敗させます。
* **取り込むときの作業**：upstream の差分を `Edge Remover.bat` に移植し、上の 4 か所の固定コミットと SHA256 を更新して、VM などで動作を確認します。
* GitHub は、60 日間動きのない公開リポジトリでは定期実行を止めます。止まった場合は、Actions の画面から有効に戻してください。

## ⚠️ 前提条件と制約

* **管理者権限必須**：管理者として実行していない場合は、エラーを表示して終了します（自動での昇格はしません）。
* **対応アーキテクチャ**：x64 / x86 のみ対応です。ARM64 などでは、エラーを表示して終了します。
* **AppX のユーザー単位の後処理**：対象は、実行したアカウントと SYSTEM です。別の管理者アカウントの資格情報で昇格した場合、元のユーザーの分は全ユーザー一括（`-AllUsers`）での削除だけになります。
* **ログ**：通常は、ログファイルを作りません。引数に `-debug` を付けて実行すると、スクリプトと同じフォルダの `Edge Remover_dbg.log` に詳細ログを書き出します（Edge アンインストーラのログも含みます）。

## ✅ 受入基準

### `Edge Remover.bat`

* 管理者権限なしで実行すると、エラーを表示して終了する。
* x64 / x86 以外の環境では、エラーを表示して終了する。
* メニューで `1`〜`4` 以外を入力すると、エラーを表示してメニューに戻る。
* 確認で `Y` 以外を答えると、何も削除せずにメニューに戻る。
* 各モードで、上表の ✔ の対象だけを削除する。
* `1` の実行後も、WebView2 の `EdgeCore\<使用中バージョン>` フォルダと `EdgeUpdate\Clients\{F3017226-...}` キーが残っている。
* 必要ファイルの SHA256 が一致しない、またはダウンロードできない場合は、削除処理を始める前に理由を表示して中止し、メニューに戻る。
* `-debug` を付けない場合、スクリプトのフォルダにログファイルが作られない。
* 終了後、このツールが読み込んだユーザーのレジストリハイブが `HKU` に残っていない。
* 終了後、スクリプトのフォルダにも `%TEMP%` にも一時リンク `System.Data.SQLite.dll` が残らない。

### `Download Offline Files.bat`

* 選んだアーキテクチャのファイルだけを、スクリプトと同じフォルダへ保存する。
* SHA256 が一致するファイルがすでにある場合は、ダウンロードせずに `SKIP` と表示する。
* ダウンロードに失敗した場合や SHA256 が一致しない場合は、`FAILED` と表示し、そのファイル（途中まで書き込んだものを含む）をフォルダに残さない。
* すべて `OK` か `SKIP` なら成功、1 つでも `FAILED` があれば件数付きの警告を表示して、メニューに戻る。
* メニューで `1`〜`4` 以外を入力すると、エラーを表示してメニューに戻る。Enter だけを押しても、前回選んだ操作は実行されない。

## 📝 出典

[ShadowWhisperer/Remove-MS-Edge](https://github.com/ShadowWhisperer/Remove-MS-Edge)（CC0 1.0）の `Batch/Both.bat`・`Edge.bat`・`Edge-Appx.bat`（コミット `79146734`）をもとに、1 本のメニュー式スクリプトにまとめ直したものです。
