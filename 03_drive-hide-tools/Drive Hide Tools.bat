@echo off
setlocal enabledelayedexpansion
title Drive Hide Tools (Multi-Selection Fix)

:: 仕様: 03_drive-hide-tools/README.md

:: ============================================================
:: 1. 実行スコープの判定（管理者: HKLM / 通常: HKCU）
:: ============================================================
openfiles >nul 2>&1
if %errorlevel% equ 0 (
    set "ROOT_KEY=HKEY_LOCAL_MACHINE"
    set "MSG_SCOPE=システム単位 (全ユーザー)"
) else (
    set "ROOT_KEY=HKEY_CURRENT_USER"
    set "MSG_SCOPE=ユーザー単位 (実行ユーザーのみ)"
)

:: ============================================================
:: 2. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
echo    ドライブ非表示設定 (Drive Hide Tools)
echo ===========================================
echo  現在のモード: %MSG_SCOPE%
echo -------------------------------------------
echo  非表示にするドライブ文字を入力してください
echo  複数の場合はスペース、カンマで区切ってください
echo  (例: "O R" / "D,E")
echo.
echo  特別なコマンド:
echo    [0]     設定をリセット（全ドライブを表示）
echo    [quit]  終了
echo -------------------------------------------
set "input="
set /p input="入力: "

if not defined input goto menu
if /i "%input%"=="quit" exit /b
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
    echo [INFO] !char! ドライブはスキップしました。
) else (
    set /a count=0
    for %%a in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
        if /i "!char!"=="%%a" (
            rem ビットシフト演算で累積 (|= を使用)
            set /a "bit_val=1 << count"
            set /a "final_val|=bit_val"
            set "selected_drives=!selected_drives!!char! "
            echo [OK] !char! ドライブを計算に含めました。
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
    echo [ERROR] 有効なドライブ文字がありません。A-C を除く A-Z を指定してください。
    pause
    goto menu
)

:: ============================================================
:: 4. レジストリ書き込み
:: ============================================================
:apply
echo.
echo 書き込み先: %ROOT_KEY%

set "REG_PATH=%ROOT_KEY%\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
reg add "%REG_PATH%" /v NoDrives /t REG_DWORD /d %final_val% /f >nul 2>&1

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] 書き込みに失敗しました。
    echo 以下を確認してください:
    echo  - 管理者権限でこのプログラムを実行しているか
    echo  - ドライブ文字の入力が正しいか
    pause
    goto menu
)

echo.
if %final_val% equ 0 (
    echo [SUCCESS] 設定をリセットしました。
    echo すべてのドライブが表示されます。
) else (
    echo [SUCCESS] 設定が完了しました。
    echo 非表示ドライブ: %selected_drives%
    echo 指定されたドライブが非表示になります。
    echo 計算結果（レジストリ値）: %final_val%
)

echo -------------------------------------------
echo.

:: ============================================================
:: 5. エクスプローラー再起動
:: ============================================================
set "refresh="
set /p refresh="エクスプローラーを再起動して反映しますか？ (Y/N): "
if /i "%refresh%"=="Y" (
    taskkill /f /im explorer.exe >nul 2>&1
    start explorer.exe
)

echo メニューに戻ります...
timeout /t 2 >nul
goto menu
