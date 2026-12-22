# Windows Native NVMe Driver Switcher（状態確認・フラグ解除専用）

NVMe SSD が実際にどのドライバで動いているかを確認し、以前のバージョンがレジストリに書き込んだ非公式フラグを削除するためのツールです。

以前のバージョンは、FeatureManagement の非公式フラグ 3 つを書き込み、Windows Server 2025 由来の Native NVMe ドライバ（`nvmedisk.sys`）を Windows 11 で有効化していました。しかし 2026 年 3 月ごろ以降の Windows 11 25H2 では、このフラグが無視されると報告されています。そのため有効化の機能は廃止し、状態確認と後始末だけを残しました（背景は下の「Native NVMe の現状」を参照）。

## 🚀 使用方法

1. `Windows Native NVMe Driver Switcher.bat` を右クリックし、**「管理者として実行」** を選択します。
2. 画面上部に、現在の状態が表示されます。
   * **使用中ドライバ**：`nvmedisk.sys`（Native）／`stornvme.sys`（従来）／判別不能
   * **残存フラグ**：下表のフラグのうち、レジストリに残っている数と、その ID
3. 目的の番号を入力して `Enter` を押します。
   * **`1`** : 残っているフラグを削除する（再起動後、従来ドライバ `stornvme.sys` で動作します）
   * **`2`** : 終了する

## 🗑 削除対象のフラグ

`HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides` の下にある、次の DWORD 値です。いずれも、以前のバージョンが書き込んでいたものです。

| 値の名前 | 備考 |
|:---|:---|
| `735209102` | Native NVMe 有効化の主フラグとされる |
| `1853569164` | 拡張機能フラグとされる |
| `156965516` | 残っていると `DISM /ScanHealth` が破損を誤検出する、という報告がある |

* Windows Server 2025 の公式キー `1176759950` は、このツールが書き込んだことのない値なので、削除の対象外です。

## 🖥 使用中ドライバの判定

| 表示 | 条件 |
|:---|:---|
| `nvmedisk.sys`（Native） | ドライバサービス `nvmedisk` が実行中 |
| `stornvme.sys`（従来） | `nvmedisk` は停止しており、`stornvme` が実行中 |
| 判別不能 | 両方とも停止している（NVMe SSD が無い、またはメーカー製ドライバを使っている） |

* ドライバは再起動するまで切り替わらないため、判定はツールの起動時に 1 回だけ行います。

## ⚠️ 注意点

* **管理者権限必須**：管理者として実行していない場合は、エラーを表示して終了します。
* **反映には再起動が必要**：フラグを削除しても、再起動するまでドライバは切り替わりません。

## 📰 Native NVMe の現状（2026 年 12 月時点の調査）

* **正式なサポートは Windows Server 2025 のみ**：Microsoft は、2025 年 10 月更新（2510-B）以降の Windows Server 2025 で、`1176759950` を使うオプトイン手順を公開しています。Windows 11 クライアント向けの公式手順と配信時期は、発表されていません。
* **Windows 11 でのフラグ方式は塞がれた**：コミュニティでは、25H2 の 26200.8117（KB5086672、2026 年 3 月）前後からフラグが無視されると報告されています。どのビルドから効かなくなったかは情報源によって違い、Microsoft の公式な説明はありません。
* **残っている手段は非公式のものだけ**：ViVeTool を使う方法などが出回っていますが、ID の出所が確認できず、将来の更新で使えなくなるおそれがあります。このリポジトリでは採用しません。
* **有効化したときに報告されている副作用**：BitLocker の回復キーを求められる、Samsung Magician などのメーカー製ツールからドライブが見えなくなる、Acronis / Veeam などのバックアップソフトがディスクを見失う、セーフモードで起動できない、などです。

参考：
[Microsoft Tech Community（Server 2025 の発表）](https://techcommunity.microsoft.com/t5/windows-server-news-and-best/announcing-native-nvme-in-windows-server-2025-ushering-in-a-new/ba-p/4477353) ／
[Thomas-Krenn Wiki](https://www.thomas-krenn.com/en/wiki/Activation_of_native_NVME_driver_in_Windows_Server_2025) ／
[Tom's Hardware](https://www.tomshardware.com/software/windows/microsoft-blocks-the-registry-hack-trick-that-unlocked-native-nvme-performance-on-windows-11) ／
[Windows Central](https://www.windowscentral.com/microsoft/windows-11/microsoft-shuts-down-windows-11-registry-hack-native-nvme-ssd-support) ／
[WinBuzzer (2026-03-24)](https://winbuzzer.com/2026/03/24/microsoft-blocks-registry-hack-faster-nvme-driver-windows-11-xcxwbn/) ／
[iTechGuides (2026-08-18)](https://www.itechguides.com/microsoft-appears-to-disable-the-nvme-registry-tweak-in-windows-11-insider-builds/) ／
[SysAdminDoc/win11-nvme-driver-patcher](https://github.com/SysAdminDoc/win11-nvme-driver-patcher)

## ✅ 受入基準

* 管理者権限なしで実行すると、エラーを表示して終了する。
* 起動時に、上の「使用中ドライバの判定」の表に従った表示が出る。
* 残っているフラグの数と、その ID が表示される。
* `1` を選ぶと、残っているフラグだけを削除し、フラグごとに「削除した／見つからない／削除に失敗した」を表示する。
* 削除するフラグが無い場合は、その旨を表示し、何も書き換えない。
* メニューで `1`・`2` 以外を入力すると、エラーを表示してメニューに戻る。
* Enter だけを押しても、前回選んだ操作が実行されない。
