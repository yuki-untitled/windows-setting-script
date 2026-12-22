@echo off
setlocal enabledelayedexpansion
title iTunes Backup Setting

:: 仕様: 05_itunes-backup-setting/README.md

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
    echo [WARNING] iTunes が起動中です。
    echo 設定を変更する前に iTunes を終了してください。
    echo.
    pause
    exit /b
)

:: ============================================================
:: 3. メインメニュー
:: ============================================================
:menu
cls
echo ==========================================
echo    iTunes 自動バックアップ設定
echo ==========================================
echo.
echo  [0] 自動バックアップを【有効化】
echo      → iPhone同期時に自動バックアップが実行されます
echo.
echo  [1] 自動バックアップを【無効化】
echo      → iPhone同期時にバックアップをスキップします
echo.
echo  [q] 終了
echo.

set "VALUE="
set /p VALUE="設定を選択してください (0, 1, q): "

if /i "%VALUE%"=="q" goto end
if "%VALUE%"=="0" (set "DESC=有効化") else if "%VALUE%"=="1" (set "DESC=無効化") else (
    echo [ERROR] 無効な入力です。0, 1, q のいずれかを入力してください。
    timeout /t 2 >nul
    goto menu
)

:: ============================================================
:: 4. 設定適用処理
:: ============================================================
echo.
echo 自動バックアップを %DESC% します...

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
    echo [ERROR] iTunes.exe が見つかりませんでした。
) else if defined APPLY_FAILED (
    echo.
    echo [ERROR] 設定を適用できませんでした。iTunes が正しくインストールされているか確認してください。
) else (
    echo.
    echo [SUCCESS] 設定が完了しました。
)

pause
goto menu

:end
exit /b

:: ============================================================
:: 5. サブルーチン
:: ============================================================
:apply_setting
set "EXE_PATH=%~1"
set "VAL=%~2"

echo  [^>] 設定適用中: %EXE_PATH%
:: 実行ファイルに引数を渡して設定変更
"%EXE_PATH%" /setPrefInt DeviceBackupsDisabled %VAL% >nul 2>&1
if %errorlevel% equ 0 (
    echo  [OK] 設定が適用されました。
    exit /b 0
)
echo  [x] 設定の適用に失敗しました。
exit /b 1
