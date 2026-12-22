@echo off
setlocal enabledelayedexpansion
title Drive Hide Tools (Multi-Selection Fix)

:: 仕様: 03_drive-hide-tools/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 実行スコープの判定（管理者: HKLM / 通常: HKCU）
:: ============================================================
openfiles >nul 2>&1
if %errorlevel% equ 0 (
    set "ROOT_KEY=HKEY_LOCAL_MACHINE"
    set "MSG_SCOPE=!M_SCOPE_MACHINE!"
) else (
    set "ROOT_KEY=HKEY_CURRENT_USER"
    set "MSG_SCOPE=!M_SCOPE_USER!"
)

:: ============================================================
:: 2. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
echo    !M_HEADER!
echo ===========================================
echo  !M_MODE! !MSG_SCOPE!
echo -------------------------------------------
echo  !M_GUIDE1!
echo  !M_GUIDE2!
echo  !M_GUIDE3!
echo.
echo  !M_SPECIAL!
echo    [0]     !M_CMD_RESET!
echo    [quit]  !M_CMD_QUIT!
echo -------------------------------------------
set "input="
set /p input="!M_PROMPT!: "

if not defined input goto menu
if /i "%input%"=="quit" goto quit
if "%input%"=="0" (
    set /a final_val=0
    goto apply
)

set /a final_val=0
set "selected_drives="

:: ============================================================
:: 3. 入力の解析（1文字ずつ分解し、A-Z をビット値へ変換）
:: ============================================================
set "temp_input=%input: =%"
set "temp_input=%temp_input:,=%"

set /a i=0
:parse_loop
set "char=!temp_input:~%i%,1!"
if "!char!"=="" goto parse_done

:: A, B, C ガード
set "is_abc=0"
for %%G in (A B C) do (if /i "!char!"=="%%G" set "is_abc=1")

if "!is_abc!"=="1" (
    echo [INFO] !M_SKIPPED! !char!
) else (
    set /a count=0
    for %%a in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
        if /i "!char!"=="%%a" (
            rem ビットシフト演算で累積 (|= を使用)
            set /a "bit_val=1 << count"
            set /a "final_val|=bit_val"
            set "selected_drives=!selected_drives!!char! "
            echo [OK] !M_ADDED! !char!
        )
        set /a count+=1
    )
)

set /a i+=1
goto parse_loop

:parse_done
:: 有効なドライブが1つも無い入力は NoDrives=0（全表示）と区別できないため弾く
if %final_val% equ 0 (
    echo.
    echo [ERROR] !M_NO_VALID!
    pause
    goto menu
)

:: ============================================================
:: 4. レジストリ書き込み
:: ============================================================
:apply
echo.
echo !M_TARGET! %ROOT_KEY%

set "REG_PATH=%ROOT_KEY%\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
reg add "%REG_PATH%" /v NoDrives /t REG_DWORD /d %final_val% /f >nul 2>&1

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] !M_WRITE_FAILED!
    echo !M_CHECK_LIST!
    echo  - !M_CHECK_ADMIN!
    echo  - !M_CHECK_INPUT!
    pause
    goto menu
)

echo.
if %final_val% equ 0 (
    echo [SUCCESS] !M_RESET_DONE!
    echo !M_RESET_NOTE!
) else (
    echo [SUCCESS] !M_SET_DONE!
    echo !M_HIDDEN_DRIVES! %selected_drives%
    echo !M_SET_NOTE!
    echo !M_REG_VALUE! %final_val%
)

echo -------------------------------------------
echo.

:: ============================================================
:: 5. エクスプローラー再起動
:: ============================================================
set "refresh="
set /p refresh="!M_ASK_RESTART! (Y/N): "
if /i "%refresh%"=="Y" (
    taskkill /f /im explorer.exe >nul 2>&1
    start explorer.exe
)

echo !M_BACK!
timeout /t 2 >nul
goto menu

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
set "M_SCOPE_MACHINE=システム単位 (全ユーザー)"
set "M_SCOPE_USER=ユーザー単位 (実行ユーザーのみ)"
set "M_HEADER=ドライブ非表示設定 (Drive Hide Tools)"
set "M_MODE=現在のモード:"
set "M_GUIDE1=非表示にするドライブ文字を入力してください"
set "M_GUIDE2=複数の場合はスペース、カンマで区切ってください"
set "M_GUIDE3=(例: O R / D,E)"
set "M_SPECIAL=特別なコマンド:"
set "M_CMD_RESET=設定をリセット（全ドライブを表示）"
set "M_CMD_QUIT=終了"
set "M_PROMPT=入力"
set "M_SKIPPED=スキップしたドライブ:"
set "M_ADDED=対象に追加したドライブ:"
set "M_NO_VALID=有効なドライブ文字がありません。A-C を除く A-Z を指定してください。"
set "M_TARGET=書き込み先:"
set "M_WRITE_FAILED=書き込みに失敗しました。"
set "M_CHECK_LIST=以下を確認してください:"
set "M_CHECK_ADMIN=管理者権限でこのプログラムを実行しているか"
set "M_CHECK_INPUT=ドライブ文字の入力が正しいか"
set "M_RESET_DONE=設定をリセットしました。"
set "M_RESET_NOTE=すべてのドライブが表示されます。"
set "M_SET_DONE=設定が完了しました。"
set "M_HIDDEN_DRIVES=非表示ドライブ:"
set "M_SET_NOTE=指定されたドライブが非表示になります。"
set "M_REG_VALUE=計算結果（レジストリ値）:"
set "M_ASK_RESTART=エクスプローラーを再起動して反映しますか？"
set "M_BACK=メニューに戻ります..."
exit /b 0

:lang_en
set "M_SCOPE_MACHINE=Machine-wide (all users)"
set "M_SCOPE_USER=Per-user (current user only)"
set "M_HEADER=Drive Hide Tools"
set "M_MODE=Current mode:"
set "M_GUIDE1=Enter the drive letters to hide."
set "M_GUIDE2=Separate multiple letters with spaces or commas."
set "M_GUIDE3=(e.g. O R / D,E)"
set "M_SPECIAL=Special commands:"
set "M_CMD_RESET=Reset (show all drives)"
set "M_CMD_QUIT=Exit"
set "M_PROMPT=Input"
set "M_SKIPPED=Skipped drive:"
set "M_ADDED=Added drive:"
set "M_NO_VALID=No valid drive letters. Specify letters from A-Z except A-C."
set "M_TARGET=Writing to:"
set "M_WRITE_FAILED=Failed to write the setting."
set "M_CHECK_LIST=Check the following:"
set "M_CHECK_ADMIN=The tool is running with the required permissions"
set "M_CHECK_INPUT=The drive letters are correct"
set "M_RESET_DONE=The setting was reset."
set "M_RESET_NOTE=All drives will be shown."
set "M_SET_DONE=The setting was applied."
set "M_HIDDEN_DRIVES=Hidden drives:"
set "M_SET_NOTE=The specified drives will be hidden."
set "M_REG_VALUE=Registry value:"
set "M_ASK_RESTART=Restart File Explorer to apply the change?"
set "M_BACK=Returning to the menu..."
exit /b 0
