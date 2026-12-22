@echo off
setlocal enabledelayedexpansion
title Windows 11 Home and Gallery Visibility Tool

:: 仕様: 02_explorer-customizer/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
:: 制御対象の定義（キーの既定値に書く名前:GUID）。名前は表示言語に関係なく英語で固定し、画面には M_NAME_<名前> を表示する
set "TARGETS=Home:{f874310e-b6b7-47dc-bc84-b9e6b38f5903} Gallery:{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}"
set "BASE_KEY=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace"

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
:menu
cls
echo ===========================================
echo    !M_HEADER!
echo ===========================================
echo  [1] !M_MENU1!
echo      !M_MENU1_NOTE!
echo.
echo  [2] !M_MENU2!
echo      !M_MENU2_NOTE!
echo.
echo  [3] !M_MENU3!
echo      !M_MENU3_NOTE!
echo.
echo  [4] !M_MENU4!
echo -------------------------------------------
set "choice="
set /p choice="!M_PROMPT! (1-4): "

if "%choice%"=="1" goto op_hide
if "%choice%"=="2" goto op_show
if "%choice%"=="3" goto restart
if "%choice%"=="4" goto quit

echo [ERROR] !M_INVALID! 1-4
timeout /t 2 >nul
goto menu

:: ============================================================
:: 4. オペレーション・ハンドラ
:: ============================================================
:op_hide
echo.
echo !M_HIDING!
call :apply_targets sub_hide
if %SUCCESS_COUNT% equ %TOTAL_COUNT% (
    echo [SUCCESS] !M_HIDE_DONE!
) else (
    echo [WARNING] !M_PARTIAL! %SUCCESS_COUNT%/%TOTAL_COUNT%
)
pause
goto menu

:op_show
echo.
echo !M_SHOWING!
call :apply_targets sub_show
if %SUCCESS_COUNT% equ %TOTAL_COUNT% (
    echo [SUCCESS] !M_SHOW_DONE!
) else (
    echo [WARNING] !M_PARTIAL! %SUCCESS_COUNT%/%TOTAL_COUNT%
)
pause
goto menu

:restart
echo.
echo !M_RESTARTING!
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto menu

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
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
set "LABEL=!M_NAME_%~1!"
set "TARGET_PATH=%BASE_KEY%\%~2"

echo  [^>] !LABEL! !M_HIDE_ITEM!
:: キーの作成と既定値の設定 (既定値は表示言語に関係なく英語名)
reg add "%TARGET_PATH%" /ve /t REG_SZ /d "%NAME%" /f >nul 2>&1
if %errorlevel% neq 0 exit /b 1

:: 非表示属性の付与
reg add "%TARGET_PATH%" /v "HiddenByDefault" /t REG_DWORD /d 1 /f >nul 2>&1
exit /b %errorlevel%

:: --- 再表示化処理 ---
:sub_show
set "LABEL=!M_NAME_%~1!"
set "TARGET_PATH=%BASE_KEY%\%~2"

REM 仕様: 02_explorer-customizer/README.md#受入基準 (5: 表示済みの項目は成功として扱う)
reg query "%TARGET_PATH%" /v "HiddenByDefault" >nul 2>&1
if %errorlevel% neq 0 (
    echo  [^>] !LABEL! !M_ALREADY_SHOWN!
    exit /b 0
)

echo  [^>] !LABEL! !M_SHOW_ITEM!
:: HiddenByDefault 値のみを削除（キー自体は残してOSの自動修復と衝突させない）
reg delete "%TARGET_PATH%" /v "HiddenByDefault" /f >nul 2>&1
exit /b %errorlevel%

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
set "M_NEED_ADMIN=右クリックして「管理者として実行」してください。"
set "M_HEADER=Windows 11 エクスプローラー表示設定"
set "M_MENU1=ホームとギャラリーを非表示 (永続化)"
set "M_MENU1_NOTE=→ エクスプローラーのホームとギャラリーを隠す"
set "M_MENU2=ホームとギャラリーを再表示 (デフォルト)"
set "M_MENU2_NOTE=→ 非表示設定を解除してデフォルトに戻す"
set "M_MENU3=エクスプローラーを再起動"
set "M_MENU3_NOTE=→ 変更をすぐに反映させる"
set "M_MENU4=終了"
set "M_PROMPT=番号を選択してください"
set "M_INVALID=無効な番号です。次の範囲で入力してください:"
set "M_HIDING=項目を非表示に設定中..."
set "M_HIDE_DONE=すべての項目を非表示に設定しました。"
set "M_SHOWING=設定をデフォルトに戻しています..."
set "M_SHOW_DONE=すべての項目を再表示に設定しました。"
set "M_PARTIAL=一部の項目しか設定できませんでした。成功数/対象数:"
set "M_RESTARTING=エクスプローラーを再起動しています..."
set "M_HIDE_ITEM=を処理中..."
set "M_SHOW_ITEM=を復元中..."
set "M_ALREADY_SHOWN=はすでに表示されています"
set "M_NAME_Home=ホーム"
set "M_NAME_Gallery=ギャラリー"
exit /b 0

:lang_en
set "M_NEED_ADMIN=Right-click the file and choose Run as administrator."
set "M_HEADER=Windows 11 File Explorer - Home and Gallery"
set "M_MENU1=Hide Home and Gallery (persistent)"
set "M_MENU1_NOTE=-> Removes Home and Gallery from the navigation pane"
set "M_MENU2=Show Home and Gallery again (default)"
set "M_MENU2_NOTE=-> Undoes the hide setting"
set "M_MENU3=Restart File Explorer"
set "M_MENU3_NOTE=-> Applies the change right away"
set "M_MENU4=Exit"
set "M_PROMPT=Select a number"
set "M_INVALID=Invalid number. Enter a number in this range:"
set "M_HIDING=Hiding the items..."
set "M_HIDE_DONE=All items are now hidden."
set "M_SHOWING=Restoring the default..."
set "M_SHOW_DONE=All items are now shown."
set "M_PARTIAL=Only some items could be changed. Succeeded/total:"
set "M_RESTARTING=Restarting File Explorer..."
set "M_HIDE_ITEM=- hiding..."
set "M_SHOW_ITEM=- restoring..."
set "M_ALREADY_SHOWN=- already shown"
set "M_NAME_Home=Home"
set "M_NAME_Gallery=Gallery"
exit /b 0
