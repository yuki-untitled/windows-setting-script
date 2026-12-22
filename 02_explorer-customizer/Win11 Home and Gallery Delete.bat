@echo off
setlocal enabledelayedexpansion
title Windows 11 Home and Gallery Visibility Tool

:: 仕様: 02_explorer-customizer/README.md

:: ============================================================
:: 1. 環境設定
:: ============================================================
:: 制御対象の定義（名称:GUID）
set "TARGETS=ホーム:{f874310e-b6b7-47dc-bc84-b9e6b38f5903} ギャラリー:{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}"
set "BASE_KEY=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace"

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
:menu
cls
echo ===========================================
echo    Windows 11 エクスプローラー表示設定
echo ===========================================
echo  [1] ホームとギャラリーを非表示 (永続化)
echo      → エクスプローラーのホームとギャラリーを隠す
echo.
echo  [2] ホームとギャラリーを再表示 (デフォルト)
echo      → 非表示設定を解除してデフォルトに戻す
echo.
echo  [3] エクスプローラーを再起動
echo      → 変更をすぐに反映させる
echo.
echo  [4] 終了
echo -------------------------------------------
set "choice="
set /p choice="番号を選択してください (1-4): "

if "%choice%"=="1" goto op_hide
if "%choice%"=="2" goto op_show
if "%choice%"=="3" goto restart
if "%choice%"=="4" goto end

echo [ERROR] 無効な番号です。1-4のいずれかを入力してください。
timeout /t 2 >nul
goto menu

:: ============================================================
:: 4. オペレーション・ハンドラ
:: ============================================================
:op_hide
echo.
echo 項目を非表示に設定中...
call :apply_targets sub_hide
if %SUCCESS_COUNT% equ %TOTAL_COUNT% (
    echo [SUCCESS] すべての項目を非表示に設定しました。
) else (
    echo [WARNING] %SUCCESS_COUNT%/%TOTAL_COUNT% の項目のみ設定されました。
)
pause
goto menu

:op_show
echo.
echo 設定をデフォルトに戻しています...
call :apply_targets sub_show
if %SUCCESS_COUNT% equ %TOTAL_COUNT% (
    echo [SUCCESS] すべての項目を再表示に設定しました。
) else (
    echo [WARNING] %SUCCESS_COUNT%/%TOTAL_COUNT% の項目のみ設定されました。
)
pause
goto menu

:restart
echo.
echo エクスプローラーを再起動しています...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto menu

:end
exit /b

:: ============================================================
:: 5. サブルーチン
:: ============================================================

:: --- 全ターゲットへ一括適用 (引数: 呼び出すサブルーチン名)。結果は SUCCESS_COUNT / TOTAL_COUNT に返す ---
:apply_targets
set /a SUCCESS_COUNT=0
set /a TOTAL_COUNT=0
for %%a in (%TARGETS%) do (
    for /f "tokens=1,2 delims=:" %%b in ("%%a") do (
        set /a TOTAL_COUNT+=1
        call :%~1 "%%b" "%%c"
        if !errorlevel! equ 0 set /a SUCCESS_COUNT+=1
    )
)
exit /b

:: --- 非表示化処理 ---
:sub_hide
set "NAME=%~1"
set "TARGET_PATH=%BASE_KEY%\%~2"

echo  [^>] %NAME% を処理中...
:: キーの作成とデフォルト名の設定
reg add "%TARGET_PATH%" /ve /t REG_SZ /d "%NAME%" /f >nul 2>&1
if %errorlevel% neq 0 exit /b 1

:: 非表示属性の付与
reg add "%TARGET_PATH%" /v "HiddenByDefault" /t REG_DWORD /d 1 /f >nul 2>&1
exit /b %errorlevel%

:: --- 再表示化処理 ---
:sub_show
set "NAME=%~1"
set "TARGET_PATH=%BASE_KEY%\%~2"

REM 仕様: 02_explorer-customizer/README.md#受入基準 (5: 表示済みの項目は成功として扱う)
reg query "%TARGET_PATH%" /v "HiddenByDefault" >nul 2>&1
if %errorlevel% neq 0 (
    echo  [^>] %NAME% はすでに表示されています
    exit /b 0
)

echo  [^>] %NAME% を復元中...
:: HiddenByDefault 値のみを削除（キー自体は残してOSの自動修復と衝突させない）
reg delete "%TARGET_PATH%" /v "HiddenByDefault" /f >nul 2>&1
exit /b %errorlevel%
