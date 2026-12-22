@echo off
setlocal enabledelayedexpansion
title Internal Drive Converter Tools (Multi-Selection Fix)

:: 仕様: 04_internal-drive-converter/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "REG_KEY=HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device"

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
:: 3. メインメニュー
:: ============================================================
:MENU
cls
echo ============================================
echo    !M_HEADER!
echo ============================================
echo.
echo 1. !M_GUIDE1!
echo    !M_GUIDE1_SEP!
echo    !M_GUIDE1_EX!
echo.
echo 2. !M_GUIDE2!
echo.
echo 3. !M_GUIDE3!
echo.
set "USER_INPUT="
set /p USER_INPUT="!M_PROMPT!: "

if "%USER_INPUT%"=="" goto quit
if /i "%USER_INPUT%"=="E" goto quit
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
echo !M_APPLYING! %USER_INPUT%

:: ============================================================
:: 4. レジストリ書き込み
:: ============================================================
reg add "%REG_KEY%" /v TreatAsInternalPort /t REG_MULTI_SZ /d "%FINAL_VAL%" /f >nul 2>&1

if %errorlevel% equ 0 (
    echo [SUCCESS] !M_SET_DONE!
    echo !M_REBOOT!
) else (
    echo [ERROR] !M_WRITE_FAILED!
)
pause
goto MENU

:: ============================================================
:: 5. リセット（設定値の削除）
:: ============================================================
:RESET
echo.
echo !M_RESETTING!
reg delete "%REG_KEY%" /v TreatAsInternalPort /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [SUCCESS] !M_RESET_DONE!
) else (
    echo [INFO] !M_RESET_NOTHING!
)
pause
goto MENU

:INVALID_INPUT
echo [ERROR] !M_INVALID!
pause
goto MENU

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

:: ============================================================
:: 6. サブルーチン
:: ============================================================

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
set "M_HEADER=内蔵ドライブ非表示設定 (storahci専用)"
set "M_GUIDE1=非表示にしたいBus Numberを入力してください。"
set "M_GUIDE1_SEP=複数ある場合はスペース、カンマで区切ってください。"
set "M_GUIDE1_EX=(例: 0 5 / 0,5)"
set "M_GUIDE2=全て再表示させたい場合は「R」を入力してください。"
set "M_GUIDE3=終了する場合は「E」を入力してください。"
set "M_PROMPT=入力してください"
set "M_APPLYING=設定を適用中... Port:"
set "M_SET_DONE=設定が完了しました。"
set "M_REBOOT=再起動後に反映されます。"
set "M_WRITE_FAILED=書き込みに失敗しました。"
set "M_RESETTING=設定を削除しています..."
set "M_RESET_DONE=リセット完了。再起動後に反映されます。"
set "M_RESET_NOTHING=リセット処理が完了しました。再起動後に反映されます。"
set "M_INVALID=無効な文字が含まれています。数字、スペース、カンマのみ使用可能です。"
exit /b 0

:lang_en
set "M_NEED_ADMIN=Right-click the file and choose Run as administrator."
set "M_HEADER=Internal Drive Converter (storahci only)"
set "M_GUIDE1=Enter the Bus Number(s) to treat as internal."
set "M_GUIDE1_SEP=Separate multiple numbers with spaces or commas."
set "M_GUIDE1_EX=(e.g. 0 5 / 0,5)"
set "M_GUIDE2=Enter R to show all drives again."
set "M_GUIDE3=Enter E to exit."
set "M_PROMPT=Input"
set "M_APPLYING=Applying the setting... Port:"
set "M_SET_DONE=The setting was applied."
set "M_REBOOT=Restart to apply."
set "M_WRITE_FAILED=Failed to write the setting."
set "M_RESETTING=Removing the setting..."
set "M_RESET_DONE=Reset complete. Restart to apply."
set "M_RESET_NOTHING=Reset finished. Restart to apply."
set "M_INVALID=Invalid characters. Use only digits, spaces and commas."
exit /b 0
