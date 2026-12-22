@echo off
setlocal enabledelayedexpansion
title Windows Native NVMe Driver Switcher (状態確認・フラグ解除専用)

:: 仕様: 01_nvme-driver-switcher/README.md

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
    echo [ERROR] 右クリックして「管理者として実行」してください。
    pause
    exit /b
)

:: ============================================================
:: 3. 使用中ドライバの判定 (再起動まで変わらないため起動時に1回だけ)
:: ============================================================
:: 仕様: 01_nvme-driver-switcher/README.md#使用中ドライバの判定
echo 使用中のドライバを確認しています...
call :detect_driver

:: ============================================================
:: 4. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
echo    Native NVMe Driver 状態確認・フラグ解除
echo ===========================================
call :show_status
echo -------------------------------------------
echo  [1] フラグを削除 (従来ドライバに戻す)
echo      → 再起動後に stornvme.sys で動作する
echo.
echo  [2] 終了
echo -------------------------------------------
echo  ※ 2026年3月頃以降の Windows 11 ではフラグによる有効化が
echo    効かなくなったため、有効化メニューは廃止しました。
echo -------------------------------------------
set "choice="
set /p choice="番号を選択してください (1-2): "

if "%choice%"=="1" goto op_remove
if "%choice%"=="2" goto end

echo [ERROR] 無効な番号です。1-2のいずれかを入力してください。
timeout /t 2 >nul
goto menu

:: ============================================================
:: 5. オペレーション・ハンドラ
:: ============================================================
:op_remove
echo.
echo フラグを削除中...
call :remove_flags
echo -------------------------------------------
if %found_count% equ 0 (
    echo [INFO] 削除するフラグはありませんでした。
) else if %removed_count% equ %found_count% (
    echo [SUCCESS] 残っていたフラグをすべて削除しました。再起動後に反映されます。
) else (
    echo [WARNING] %removed_count%/%found_count% のフラグのみ削除しました。
)
pause
goto menu

:end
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
if "%DRIVER_STATE%"=="native" echo [DRIVER] nvmedisk.sys (Native NVMe) で動作中
if "%DRIVER_STATE%"=="legacy" echo [DRIVER] stornvme.sys (従来) で動作中
if "%DRIVER_STATE%"=="unknown" echo [DRIVER] 判別不能 (NVMe SSD が無いか、メーカー製ドライバを使用中)

set /a flag_count=0
set /a flag_total=0
for %%f in (%FLAGS%) do (
    set /a flag_total+=1
    reg query "%KEY%" /v %%f >nul 2>&1
    if !errorlevel! equ 0 (
        set /a flag_count+=1
        echo  [*] Flag %%f : 残存
    )
)
echo [FLAGS]  残存フラグ %flag_count%/%flag_total%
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
