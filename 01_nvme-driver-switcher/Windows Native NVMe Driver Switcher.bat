@echo off
setlocal enabledelayedexpansion
title Windows Native NVMe Driver Switcher

:: 仕様: 01_nvme-driver-switcher/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "KEY=HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides"
:: 以前のバージョンが書き込んでいた非公式フラグ (仕様: 01_nvme-driver-switcher/README.md#削除対象のフラグ)
set "FLAGS=735209102 1853569164 156965516"

:: ============================================================
:: 2. 管理者権限チェック
:: ============================================================
openfiles >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] !M_NEED_ADMIN!
    pause
    goto quit
)

:: ============================================================
:: 3. 使用中ドライバの判定 (再起動まで変わらないため起動時に1回だけ)
:: ============================================================
:: 仕様: 01_nvme-driver-switcher/README.md#使用中ドライバの判定
echo !M_CHECKING!
call :detect_driver

:: ============================================================
:: 4. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
echo    !M_HEADER!
echo ===========================================
call :show_status
echo -------------------------------------------
echo  [1] !M_MENU1!
echo      !M_MENU1_NOTE!
echo.
echo  [2] !M_MENU2!
echo -------------------------------------------
echo  !M_NOTICE1!
echo  !M_NOTICE2!
echo -------------------------------------------
set "choice="
set /p choice="!M_PROMPT! (1-2): "

if "%choice%"=="1" goto op_remove
if "%choice%"=="2" goto quit

echo [ERROR] !M_INVALID! 1-2
timeout /t 2 >nul
goto menu

:: ============================================================
:: 5. オペレーション・ハンドラ
:: ============================================================
:op_remove
echo.
echo !M_REMOVING!
call :remove_flags
echo -------------------------------------------
if %found_count% equ 0 (
    echo [INFO] !M_NO_FLAGS!
) else if %removed_count% equ %found_count% (
    echo [SUCCESS] !M_REMOVED_ALL!
) else (
    echo [WARNING] !M_REMOVED_PART! %removed_count%/%found_count%
)
pause
goto menu

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

:: ============================================================
:: 6. サブルーチン
:: ============================================================

:: --- 使用中ドライバを DRIVER_STATE に返す (native / legacy / unknown) ---
:detect_driver
set "DRIVER_STATE=unknown"
call :is_driver_running nvmedisk
if %errorlevel% equ 10 (
    set "DRIVER_STATE=native"
    exit /b
)
call :is_driver_running stornvme
if %errorlevel% equ 10 set "DRIVER_STATE=legacy"
exit /b

:: --- ドライバサービスが実行中なら 10 を返す (引数: サービス名)。PowerShell 自体の失敗 (1) と区別するため 10 を使う ---
:is_driver_running
powershell -noprofile -c "exit (10 * [int]((Get-CimInstance Win32_SystemDriver -Filter 'Name=''%~1''').State -eq 'Running'))" >nul 2>&1
exit /b %errorlevel%

:: --- 現在の状態表示 ---
:show_status
if "%DRIVER_STATE%"=="native" echo [DRIVER] !M_DRV_NATIVE!
if "%DRIVER_STATE%"=="legacy" echo [DRIVER] !M_DRV_LEGACY!
if "%DRIVER_STATE%"=="unknown" echo [DRIVER] !M_DRV_UNKNOWN!

set /a flag_count=0
set /a flag_total=0
for %%f in (%FLAGS%) do (
    set /a flag_total+=1
    reg query "%KEY%" /v %%f >nul 2>&1
    if !errorlevel! equ 0 (
        set /a flag_count+=1
        echo  [*] Flag %%f : !M_FLAG_LEFT!
    )
)
echo [FLAGS]  !M_FLAGS_LEFT! %flag_count%/%flag_total%
exit /b

:: --- 残っているフラグだけを削除。結果は found_count / removed_count に返す ---
:remove_flags
set /a found_count=0
set /a removed_count=0
for %%f in (%FLAGS%) do (
    reg query "%KEY%" /v %%f >nul 2>&1
    if !errorlevel! equ 0 (
        set /a found_count+=1
        reg delete "%KEY%" /v %%f /f >nul 2>&1
        if !errorlevel! equ 0 (
            set /a removed_count+=1
            echo  [-] Flag %%f : REMOVED
        ) else (
            echo  [x] Flag %%f : FAILED
        )
    ) else (
        echo  [ ] Flag %%f : NOT FOUND
    )
)
exit /b

:: --- 表示言語の決定とコードページの切り替え (引数: スクリプトの引数) ---
:: 仕様: README.md#表示言語日本語--english
:init_lang
set "ORIG_CP="
for /f "tokens=2 delims=:." %%c in ('chcp') do set /a "ORIG_CP=%%c" >nul 2>&1
chcp 65001 >nul
set "UI_LANG="
:init_lang.args
if "%~1"=="" goto init_lang.detect
if /i "%~1"=="-lang" (
    if /i "%~2"=="ja" set "UI_LANG=ja"
    if /i "%~2"=="en" set "UI_LANG=en"
    shift
)
shift
goto init_lang.args
:init_lang.detect
if not defined UI_LANG for /f %%l in ('powershell -noprofile -c "(Get-UICulture).TwoLetterISOLanguageName" 2^>nul') do set "UI_LANG=%%l"
if /i not "%UI_LANG%"=="ja" set "UI_LANG=en"
call :lang_%UI_LANG%
exit /b 0

:: ============================================================
:: 7. メッセージ (日本語 / English)。両方に同じ変数を定義する。! ^ " は使わない
:: ============================================================
:lang_ja
set "M_NEED_ADMIN=右クリックして「管理者として実行」してください。"
set "M_CHECKING=使用中のドライバを確認しています..."
set "M_HEADER=Native NVMe Driver 状態確認・フラグ解除"
set "M_MENU1=フラグを削除 (従来ドライバに戻す)"
set "M_MENU1_NOTE=→ 再起動後に stornvme.sys で動作する"
set "M_MENU2=終了"
set "M_NOTICE1=※ 2026年3月頃以降の Windows 11 ではフラグによる有効化が"
set "M_NOTICE2=  効かなくなったため、有効化メニューは廃止しました。"
set "M_PROMPT=番号を選択してください"
set "M_INVALID=無効な番号です。次の範囲で入力してください:"
set "M_REMOVING=フラグを削除中..."
set "M_NO_FLAGS=削除するフラグはありませんでした。"
set "M_REMOVED_ALL=残っていたフラグをすべて削除しました。再起動後に反映されます。"
set "M_REMOVED_PART=一部のフラグしか削除できませんでした。削除数/残存数:"
set "M_DRV_NATIVE=nvmedisk.sys (Native NVMe) で動作中"
set "M_DRV_LEGACY=stornvme.sys (従来) で動作中"
set "M_DRV_UNKNOWN=判別不能 (NVMe SSD が無いか、メーカー製ドライバを使用中)"
set "M_FLAG_LEFT=残存"
set "M_FLAGS_LEFT=残存フラグ"
exit /b 0

:lang_en
set "M_NEED_ADMIN=Right-click the file and choose Run as administrator."
set "M_CHECKING=Checking the driver in use..."
set "M_HEADER=Native NVMe Driver - Status and Flag Cleanup"
set "M_MENU1=Remove the flags (go back to the standard driver)"
set "M_MENU1_NOTE=-> stornvme.sys is used after a restart"
set "M_MENU2=Exit"
set "M_NOTICE1=* Since around March 2026, Windows 11 ignores these flags,"
set "M_NOTICE2=  so the enable option has been removed."
set "M_PROMPT=Select a number"
set "M_INVALID=Invalid number. Enter a number in this range:"
set "M_REMOVING=Removing the flags..."
set "M_NO_FLAGS=No flags to remove."
set "M_REMOVED_ALL=All remaining flags were removed. Restart to apply."
set "M_REMOVED_PART=Only some flags could be removed. Removed/found:"
set "M_DRV_NATIVE=Running on nvmedisk.sys (Native NVMe)"
set "M_DRV_LEGACY=Running on stornvme.sys (standard)"
set "M_DRV_UNKNOWN=Unknown (no NVMe SSD, or a vendor driver is in use)"
set "M_FLAG_LEFT=present"
set "M_FLAGS_LEFT=Remaining flags"
exit /b 0
