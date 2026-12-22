@echo off
setlocal enabledelayedexpansion
title iTunes Backup Setting

:: 仕様: 05_itunes-backup-setting/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
:: iTunes.exe のインストール候補パスを定義
set "CHECK_PATHS="iTunes.exe" "%ProgramFiles%\iTunes\iTunes.exe" "%ProgramFiles(x86)%\iTunes\iTunes.exe""

:: ============================================================
:: 2. iTunes 起動中チェック
:: ============================================================
tasklist | find /i "iTunes.exe" >nul
if %errorlevel% equ 0 (
    echo.
    echo [WARNING] !M_RUNNING!
    echo !M_RUNNING_NOTE!
    echo.
    pause
    goto quit
)

:: ============================================================
:: 3. メインメニュー
:: ============================================================
:menu
cls
echo ==========================================
echo    !M_HEADER!
echo ==========================================
echo.
echo  [0] !M_MENU0!
echo      !M_MENU0_NOTE!
echo.
echo  [1] !M_MENU1!
echo      !M_MENU1_NOTE!
echo.
echo  [q] !M_MENUQ!
echo.

set "VALUE="
set /p VALUE="!M_PROMPT! (0, 1, q): "

if /i "%VALUE%"=="q" goto quit
if "%VALUE%"=="0" (set "DESC=!M_DESC0!") else if "%VALUE%"=="1" (set "DESC=!M_DESC1!") else (
    echo [ERROR] !M_INVALID!
    timeout /t 2 >nul
    goto menu
)

:: ============================================================
:: 4. 設定適用処理
:: ============================================================
echo.
echo !M_APPLYING! !DESC!

:: Microsoft Store版(whereで解決)か、通常パスにファイルがあるか。最初に見つかった1つだけ適用する
:: (括弧ブロック内の :: コメントは構文解析を壊すため、ブロックの外に置く)
set "FOUND="
set "APPLY_FAILED="
for %%p in (%CHECK_PATHS%) do (
    if not defined FOUND (
        set "TARGET=%%~p"
        where "!TARGET!" >nul 2>&1
        if !errorlevel! equ 0 (
            call :apply_setting "!TARGET!" %VALUE% || set "APPLY_FAILED=1"
            set "FOUND=1"
        ) else if exist "!TARGET!" (
            call :apply_setting "!TARGET!" %VALUE% || set "APPLY_FAILED=1"
            set "FOUND=1"
        )
    )
)

:: 仕様: 05_itunes-backup-setting/README.md#受入基準 (6: 適用に失敗したら SUCCESS を出さない)
if not defined FOUND (
    echo [ERROR] !M_NOT_FOUND!
) else if defined APPLY_FAILED (
    echo.
    echo [ERROR] !M_APPLY_FAILED!
) else (
    echo.
    echo [SUCCESS] !M_DONE!
)

pause
goto menu

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

:: ============================================================
:: 5. サブルーチン
:: ============================================================
:apply_setting
set "EXE_PATH=%~1"
set "VAL=%~2"

echo  [^>] !M_TARGET! %EXE_PATH%
:: 実行ファイルに引数を渡して設定変更
"%EXE_PATH%" /setPrefInt DeviceBackupsDisabled %VAL% >nul 2>&1
if %errorlevel% equ 0 (
    echo  [OK] !M_APPLIED!
    exit /b 0
)
echo  [x] !M_APPLY_ONE_FAILED!
exit /b 1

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
:: 6. メッセージ (日本語 / English)。両方に同じ変数を定義する。! ^ " は使わない
:: ============================================================
:lang_ja
set "M_RUNNING=iTunes が起動中です。"
set "M_RUNNING_NOTE=設定を変更する前に iTunes を終了してください。"
set "M_HEADER=iTunes 自動バックアップ設定"
set "M_MENU0=自動バックアップを【有効化】"
set "M_MENU0_NOTE=→ iPhone同期時に自動バックアップが実行されます"
set "M_MENU1=自動バックアップを【無効化】"
set "M_MENU1_NOTE=→ iPhone同期時にバックアップをスキップします"
set "M_MENUQ=終了"
set "M_PROMPT=設定を選択してください"
set "M_DESC0=有効化"
set "M_DESC1=無効化"
set "M_INVALID=無効な入力です。0, 1, q のいずれかを入力してください。"
set "M_APPLYING=自動バックアップの設定を変更します:"
set "M_NOT_FOUND=iTunes.exe が見つかりませんでした。"
set "M_APPLY_FAILED=設定を適用できませんでした。iTunes が正しくインストールされているか確認してください。"
set "M_DONE=設定が完了しました。"
set "M_TARGET=設定適用中:"
set "M_APPLIED=設定が適用されました。"
set "M_APPLY_ONE_FAILED=設定の適用に失敗しました。"
exit /b 0

:lang_en
set "M_RUNNING=iTunes is running."
set "M_RUNNING_NOTE=Quit iTunes before changing the setting."
set "M_HEADER=iTunes Automatic Backup Setting"
set "M_MENU0=ENABLE automatic backup"
set "M_MENU0_NOTE=-> A backup runs every time you sync an iPhone"
set "M_MENU1=DISABLE automatic backup"
set "M_MENU1_NOTE=-> The backup is skipped when you sync an iPhone"
set "M_MENUQ=Exit"
set "M_PROMPT=Select an option"
set "M_DESC0=Enable"
set "M_DESC1=Disable"
set "M_INVALID=Invalid input. Enter 0, 1 or q."
set "M_APPLYING=Changing the automatic backup setting:"
set "M_NOT_FOUND=iTunes.exe was not found."
set "M_APPLY_FAILED=The setting could not be applied. Check that iTunes is installed correctly."
set "M_DONE=The setting was applied."
set "M_TARGET=Applying to:"
set "M_APPLIED=The setting was applied."
set "M_APPLY_ONE_FAILED=Failed to apply the setting."
exit /b 0
