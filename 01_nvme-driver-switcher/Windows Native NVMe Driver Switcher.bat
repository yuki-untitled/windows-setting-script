@echo off
setlocal enabledelayedexpansion
title Windows Native NVMe Driver Switcher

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

:: ステータス判定
set "match_count=0"
for %%f in (%FLAGS%) do (
    reg query "%KEY%" /v %%f >nul 2>&1
    if !errorlevel! equ 0 set /a match_count+=1
)

:: 表示判定ロジック
if %match_count% equ 3 (
    echo [STATUS] ★有効 (Native Mode: nvmedisk.sys)
)
if %match_count% equ 0 (
    echo [STATUS] ☆無効 (Legacy Mode: disk.sys)
)
if %match_count% gtr 0 if %match_count% lss 3 (
    echo [STATUS] △一部適用済み (%match_count%/3 適用)
)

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
if "%choice%"=="3" goto exit

echo [ERROR] 無効な番号です。1?3のいずれかを入力してください。
timeout /t 2 >nul
goto menu

:: ============================================================
:: 4. オペレーション・ハンドラ
:: ============================================================
:op_enable
echo.
echo 設定を適用中...
set /a success_count=0
set /a total_count=0
for %%f in (%FLAGS%) do (
    set /a total_count+=1
    reg add "%KEY%" /v %%f /t REG_DWORD /d 1 /f >nul 2>&1
    if !errorlevel! equ 0 (
        echo  [+] Flag %%f : OK
        set /a success_count+=1
    ) else (
        echo  [!] Flag %%f : FAILED
    )
)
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
set /a success_count=0
set /a total_count=0
for %%f in (%FLAGS%) do (
    set /a total_count+=1
    reg delete "%KEY%" /v %%f /f >nul 2>&1
    if !errorlevel! equ 0 (
        echo  [-] Flag %%f : REMOVED
        set /a success_count+=1
    ) else (
        echo  [ ] Flag %%f : NOT FOUND
    )
)
echo -------------------------------------------
if %success_count% equ %total_count% (
    echo [SUCCESS] すべてのフラグを削除しました。
) else (
    echo [WARNING] %success_count%/%total_count% のフラグが削除されました。
)
echo 再起動後に反映されます。
pause
goto menu

:exit
exit /b