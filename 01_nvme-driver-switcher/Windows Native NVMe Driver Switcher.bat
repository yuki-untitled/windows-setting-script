@echo off
setlocal enabledelayedexpansion
title Windows Native NVMe Driver Switcher

:: 仕様: 01_nvme-driver-switcher/README.md

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "KEY=HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides"
set "FLAGS=735209102 1853569164 156965516"

:: ============================================================
:: 2. 管理者権限チェック
:: ============================================================
openfiles >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 管理者として実行してください。
    pause
    exit /b
)

:: ============================================================
:: 3. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
echo    Native NVMe Driver (Windows 11 24H2+)
echo ===========================================

call :show_status

echo -------------------------------------------
echo  [1] 有効化 (Native Mode に切り替え)
echo      → nvmedisk.sys を使用する Windows 11 24H2+ の高速モード
echo  [2] 無効化 (Legacy Mode に戻す)
echo      → disk.sys を使用する従来モード
echo  [3] 終了
echo -------------------------------------------
set /p choice="番号を選択してください (1-3): "

if "%choice%"=="1" goto op_enable
if "%choice%"=="2" goto op_disable
if "%choice%"=="3" goto end

echo [ERROR] 無効な番号です。1-3のいずれかを入力してください。
timeout /t 2 >nul
goto menu

:: ============================================================
:: 4. オペレーション・ハンドラ
:: ============================================================
:op_enable
echo.
echo 設定を適用中...
call :apply_flags add
echo -------------------------------------------
if %success_count% equ %total_count% (
    echo [SUCCESS] すべてのフラグを有効化しました。
) else (
    echo [WARNING] %success_count%/%total_count% のフラグが有効化されました。
)
echo 再起動後に反映されます。
pause
goto menu

:op_disable
echo.
echo 設定を解除中...
call :apply_flags delete
echo -------------------------------------------
if %success_count% equ %total_count% (
    echo [SUCCESS] すべてのフラグを削除しました。
) else (
    echo [WARNING] %success_count%/%total_count% のフラグが削除されました。
)
echo 再起動後に反映されます。
pause
goto menu

:end
exit /b

:: ============================================================
:: 5. サブルーチン
:: ============================================================

:: --- 現在のステータス表示 ---
:show_status
set /a match_count=0
for %%f in (%FLAGS%) do (
    reg query "%KEY%" /v %%f >nul 2>&1
    if !errorlevel! equ 0 set /a match_count+=1
)

if %match_count% equ 3 echo [STATUS] ★有効 (Native Mode: nvmedisk.sys)
if %match_count% equ 0 echo [STATUS] ☆無効 (Legacy Mode: disk.sys)
if %match_count% gtr 0 if %match_count% lss 3 echo [STATUS] △一部適用済み (%match_count%/3 適用)
exit /b

:: --- 全フラグへ一括適用 (引数: add / delete)。結果は success_count / total_count に返す ---
:apply_flags
set /a success_count=0
set /a total_count=0
for %%f in (%FLAGS%) do (
    set /a total_count+=1
    if "%~1"=="add" (
        reg add "%KEY%" /v %%f /t REG_DWORD /d 1 /f >nul 2>&1
    ) else (
        reg delete "%KEY%" /v %%f /f >nul 2>&1
    )
    if !errorlevel! equ 0 (
        set /a success_count+=1
        if "%~1"=="add" (echo  [+] Flag %%f : OK) else (echo  [-] Flag %%f : REMOVED)
    ) else (
        if "%~1"=="add" (echo  [!] Flag %%f : FAILED) else (echo  [ ] Flag %%f : NOT FOUND)
    )
)
exit /b
