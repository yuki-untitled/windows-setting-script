# Windows Native NVMe Driver Switcher — NVMe SSD の使用中ドライバ確認と、旧版が書き込んだ有効化フラグの削除

日本語 | [English](./README.en.md)

## Issue

なし（Issue 未作成）

## 目的（Why）

以前のバージョンは、FeatureManagement の非公式フラグ 3 つを書き込み、Windows Server 2025 由来の Native NVMe ドライバ（`nvmedisk.sys`）を Windows 11 で有効化していた。2026 年 3 月ごろ以降の Windows 11 25H2 ではこのフラグが無視されると報告されており、フラグが残っていても実際は従来ドライバのまま、という食い違いが起きる。

過去にフラグを書き込んだ PC で、実際に使われているドライバを確かめ、残ったフラグを削除できるようにする。

### 背景：Native NVMe の現状（2026 年 12 月時点の調査）

* **正式なサポートは Windows Server 2025 のみ**：Microsoft は、2025 年 10 月更新（2510-B）以降の Windows Server 2025 向けに、`1176759950` を使うオプトイン手順を公開している。Windows 11 クライアント向けの公式手順と配信時期は発表されていない。
* **Windows 11 でのフラグ方式は塞がれた**：コミュニティでは、25H2 の 26200.8117（KB5086672、2026 年 3 月）前後からフラグが無視されると報告されている。どのビルドからかは情報源によって違い、Microsoft の公式な説明は無い。
* **残っている手段は非公式のものだけ**：ViVeTool を使う方法などが出回っているが、ID の出所が確認できず、将来の更新で使えなくなるおそれがある。このリポジトリでは採用しない。
* **有効化したときに報告されている副作用**：BitLocker の回復キーを求められる、Samsung Magician などのメーカー製ツールからドライブが見えなくなる、Acronis / Veeam などのバックアップソフトがディスクを見失う、セーフモードで起動できない。

## 実現内容（What）

### 使用方法

1. `Windows Native NVMe Driver Switcher.bat` を右クリックし、「管理者として実行」を選ぶ。
2. 画面上部に、現在の状態が表示される。
   * **使用中ドライバ**：`nvmedisk.sys`（Native）／`stornvme.sys`（従来）／判別不能
   * **残存フラグ**：下表のフラグのうち、レジストリに残っている数と、その ID
3. 番号を入力して `Enter` を押す。
   * **`1`**：残っているフラグを削除する（再起動後、従来ドライバ `stornvme.sys` で動作する）
   * **`2`**：終了する

### 削除対象のフラグ

`HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides` の下にある次の DWORD 値。いずれも以前のバージョンが書き込んでいたもの。

| 値の名前 | 備考 |
|:---|:---|
| `735209102` | Native NVMe 有効化の主フラグとされる |
| `1853569164` | 拡張機能フラグとされる |
| `156965516` | 残っていると `DISM /ScanHealth` が破損を誤検出する、という報告がある |

### 使用中ドライバの判定

| 表示 | 条件 |
|:---|:---|
| `nvmedisk.sys`（Native） | ドライバサービス `nvmedisk` が実行中 |
| `stornvme.sys`（従来） | `nvmedisk` が停止しており、`stornvme` が実行中 |
| 判別不能 | 両方とも停止している（NVMe SSD が無い、またはメーカー製ドライバを使っている） |

* ドライバは再起動するまで切り替わらないため、判定はツールの起動時に 1 回だけ行う。

## 受入基準

1. **管理者権限なしで実行**：エラーを表示して終了し、レジストリを変更しない。
2. **起動時に `nvmedisk` が実行中**：「nvmedisk.sys (Native NVMe) で動作中」と表示する。
3. **起動時に `nvmedisk` が停止し `stornvme` が実行中**：「stornvme.sys (従来) で動作中」と表示する。
4. **起動時に両方とも停止**：「判別不能」と表示する。
5. **フラグが残っている状態でメニューを表示**：残っている各フラグの ID と、「残存フラグ 残っている数/3」を表示する。
6. **フラグが残っている状態で `1` を選ぶ**：残っているフラグだけを削除し、フラグごとに `REMOVED`／`NOT FOUND`／`FAILED` を表示する。すべて削除できれば `[SUCCESS]`、1 つでも失敗すれば「削除できた数/残っていた数」付きの `[WARNING]` を表示する。
7. **フラグが 1 つも無い状態で `1` を選ぶ**：「削除するフラグはありませんでした」と表示し、レジストリを変更しない。
8. **`1`・`2` 以外を入力**：エラーを表示し、2 秒後にメニューに戻る。
9. **2 周目以降に何も入力せず `Enter` を押す**：前回の操作は実行せず、8 と同じ扱いになる。

## 制約・関連機能

* 画面は日本語と英語に対応する（[表示言語](../README.md#表示言語日本語--english)）。受入基準に書いた画面の文言は、日本語で表示したときのもの。
* フラグを削除しても、再起動するまでドライバは切り替わらない。
* Windows Server 2025 の公式キー `1176759950` は、このツールが書き込んだことのない値なので、削除の対象外。
* フォルダ名とファイル名は、有効化機能があったころの名前（Switcher）のまま。
* 参考：
  [Microsoft Tech Community（Server 2025 の発表）](https://techcommunity.microsoft.com/t5/windows-server-news-and-best/announcing-native-nvme-in-windows-server-2025-ushering-in-a-new/ba-p/4477353) ／
  [Thomas-Krenn Wiki](https://www.thomas-krenn.com/en/wiki/Activation_of_native_NVME_driver_in_Windows_Server_2025) ／
  [Tom's Hardware](https://www.tomshardware.com/software/windows/microsoft-blocks-the-registry-hack-trick-that-unlocked-native-nvme-performance-on-windows-11) ／
  [Windows Central](https://www.windowscentral.com/microsoft/windows-11/microsoft-shuts-down-windows-11-registry-hack-native-nvme-ssd-support) ／
  [WinBuzzer (2026-03-24)](https://winbuzzer.com/2026/03/24/microsoft-blocks-registry-hack-faster-nvme-driver-windows-11-xcxwbn/) ／
  [iTechGuides (2026-08-18)](https://www.itechguides.com/microsoft-appears-to-disable-the-nvme-registry-tweak-in-windows-11-insider-builds/) ／
  [SysAdminDoc/win11-nvme-driver-patcher](https://github.com/SysAdminDoc/win11-nvme-driver-patcher)

## 変更理由

* 2026-12-22：有効化フラグが Windows 11 25H2 で無視されるようになり、状態表示が実際のドライバと食い違っていたため、有効化機能を廃止して、実ドライバの判定とフラグ削除専用にした。
* 2026-12-22：仕様の書式をリポジトリ内で統一し、実装手順（How）の記述を除いた。
* 2026-12-22：日本以外の利用者も使えるよう、画面を日本語と英語に対応させ、英語版の README（`README.en.md`）を追加した。
