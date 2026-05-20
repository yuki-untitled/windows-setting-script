@echo off
setlocal enabledelayedexpansion
title Internal Drive Converter Tools (Multi-Selection Fix)

:: 管理者権限チェック
openfiles >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 右クリックして「管理者として実行」してください。
    pause
    exit /b
)

:MENU
cls
echo ============================================
echo    内蔵ドライブ非表示設定 (storahci専用)
echo ============================================
echo.
echo 1. 非表示にしたいBus Numberを入力してください。
echo	複数ある場合はスペース、カンマで区切ってください。
echo    (例: "0 5" / "0,5")
echo.
echo 2. 全て再表示させたい場合は「R」を入力してください。
echo.
echo 3. 終了する場合は「E」を入力してください。
echo.
set /p USER_INPUT="入力してください: "

if "%USER_INPUT%"=="" exit /b
if /i "%USER_INPUT%"=="E" exit /b
if /i "%USER_INPUT%"=="R" goto RESET

:: 入力値の検証（数字、スペース、カンマ、セミコロン以外の文字が含まれていないか確認）
setlocal enabledelayedexpansion
set "VALID=1"
for /f \"tokens=*\" %%A in (\"!USER_INPUT!\") do (
    set \"TEMP_INPUT=%%A\"
)
for /l %%i in (0,1,100) do (
    set \"CHAR=!TEMP_INPUT:~%%i,1!\"
    if not \"!CHAR!\"==\"\" (
        if not \"!CHAR: =!\"==\"!TEMP_INPUT:~%%i,1!\" (echo [ERROR] 無効な文字が含まれています。数字、スペース、カンマのみ使用可能です。&pause&goto MENU)
        if not \"!CHAR:,=!\"==\"!TEMP_INPUT:~%%i,1!\" (echo [ERROR] 無効な文字が含まれています。数字、スペース、カンマのみ使用可能です。&pause&goto MENU)
        if not \"!CHAR:0=!\"==\"!TEMP_INPUT:~%%i,1!\" (echo [ERROR] 無効な文字が含まれています。数字、スペース、カンマのみ使用可能です。&pause&goto MENU)
    )
)
endlocal

:: 入力の整形
set "FINAL_VAL=%USER_INPUT:,=\0%"
set "FINAL_VAL=%FINAL_VAL: =\0%"

:: ★重要：末尾に \0 を追加して終端処理を行う（5が消える現象を回避）
set "FINAL_VAL=%FINAL_VAL%\0"

echo.
echo 設定を適用中 (Port: %USER_INPUT%)...

:: レジストリへの書き込み
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device" /v TreatAsInternalPort /t REG_MULTI_SZ /d "%FINAL_VAL%" /f >nul 2>&1

if %errorlevel% equ 0 (
    echo [SUCCESS] 設定が完了しました。
    echo 再起動後に反映されます。
) else (
    echo [ERROR] 書き込みに失敗しました。
)
pause
goto MENU

:RESET
echo.
echo 設定を削除しています...
reg delete "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device" /v TreatAsInternalPort /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] リセット完了。再起動後に反映されます。
) else (
    echo [INFO] リセット処理が完了しました。再起動後に反映されます。
)
pause
goto MENU