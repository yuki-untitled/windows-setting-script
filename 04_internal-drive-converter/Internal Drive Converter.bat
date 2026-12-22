@echo off
setlocal enabledelayedexpansion
title Internal Drive Converter Tools (Multi-Selection Fix)

:: 仕様: 04_internal-drive-converter/README.md

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "REG_KEY=HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device"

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
:: 3. メインメニュー
:: ============================================================
:MENU
cls
echo ============================================
echo    内蔵ドライブ非表示設定 (storahci専用)
echo ============================================
echo.
echo 1. 非表示にしたいBus Numberを入力してください。
echo    複数ある場合はスペース、カンマで区切ってください。
echo    (例: "0 5" / "0,5")
echo.
echo 2. 全て再表示させたい場合は「R」を入力してください。
echo.
echo 3. 終了する場合は「E」を入力してください。
echo.
set "USER_INPUT="
set /p USER_INPUT="入力してください: "

if "%USER_INPUT%"=="" exit /b
if /i "%USER_INPUT%"=="E" exit /b
if /i "%USER_INPUT%"=="R" goto RESET

:: 入力値の検証（数字、スペース、カンマ以外の文字が残らないこと）
set "REST=!USER_INPUT!"
for %%d in (0 1 2 3 4 5 6 7 8 9) do set "REST=!REST:%%d=!"
set "REST=!REST:,=!"
set "REST=!REST: =!"
if defined REST goto INVALID_INPUT

:: 入力の整形（カンマをスペースに統一し、各値の後ろに \0 を付ける）
:: ★重要：末尾にも \0 を付けて終端処理を行う（5が消える現象を回避）
set "FINAL_VAL="
set "NORMALIZED=!USER_INPUT:,= !"
for %%n in (!NORMALIZED!) do set "FINAL_VAL=!FINAL_VAL!%%n\0"
if not defined FINAL_VAL goto INVALID_INPUT

echo.
echo 設定を適用中 (Port: %USER_INPUT%)...

:: ============================================================
:: 4. レジストリ書き込み
:: ============================================================
reg add "%REG_KEY%" /v TreatAsInternalPort /t REG_MULTI_SZ /d "%FINAL_VAL%" /f >nul 2>&1

if %errorlevel% equ 0 (
    echo [SUCCESS] 設定が完了しました。
    echo 再起動後に反映されます。
) else (
    echo [ERROR] 書き込みに失敗しました。
)
pause
goto MENU

:: ============================================================
:: 5. リセット（設定値の削除）
:: ============================================================
:RESET
echo.
echo 設定を削除しています...
reg delete "%REG_KEY%" /v TreatAsInternalPort /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] リセット完了。再起動後に反映されます。
) else (
    echo [INFO] リセット処理が完了しました。再起動後に反映されます。
)
pause
goto MENU

:INVALID_INPUT
echo [ERROR] 無効な文字が含まれています。数字、スペース、カンマのみ使用可能です。
pause
goto MENU
