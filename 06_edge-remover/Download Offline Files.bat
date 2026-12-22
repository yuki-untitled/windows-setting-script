@echo off
setlocal disabledelayedexpansion
title Edge Remover - Download Offline Files

:: 仕様: 06_edge-remover/README.md#オフライン用ファイルの事前ダウンロード
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en。表示は :say で行う)
:: URL とハッシュは Edge Remover.bat・仕様の表・DOWNLOADS.txt と一致させる

:: ============================================================
:: 0. 表示言語とコードページ
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "SCRIPT_DIR=%~dp0"
set "SRC_URL=https://raw.githubusercontent.com/ShadowWhisperer/Remove-MS-Edge/79146734e1b901d7709357bcb8c177475d672084/_Source"
:: ダウンロード対象の定義（ファイル名:SHA256）
set "X64_FILES=setup.x64.exe:0950336e0d633eb645e0cf66780d2102a182caa184264d4f62146fe229f636e7 System.Data.SQLite.x64.dll:1b3742c5bd1b3051ae396c6e62d1037565ca0cbbedb35b460f7d10a70c30376f"
set "X86_FILES=setup.x86.exe:97935c67fe17c388cff6c498b565130f9262ea9518150303fff08576c67cfd9d System.Data.SQLite.x86.dll:845f7cbae72cf0a09a7f8740029ea9a15cb3a51c0b883b67b6ff1fc15fb26729"

:: ============================================================
:: 2. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
call :say M_HEADER
echo ===========================================
set "_m= %M_SAVE_TO% %SCRIPT_DIR%"
call :say _m
echo -------------------------------------------
set "_m= [1] %M_MENU1%"
call :say _m
echo      -^> setup.x64.exe / System.Data.SQLite.x64.dll
echo.
set "_m= [2] %M_MENU2%"
call :say _m
echo      -^> setup.x86.exe / System.Data.SQLite.x86.dll
echo.
set "_m= [3] %M_MENU3%"
call :say _m
echo.
set "_m= [4] %M_MENU4%"
call :say _m
echo -------------------------------------------
set "choice="
set /p choice="%M_PROMPT% (1-4): "

set "TARGETS="
if "%choice%"=="1" set "TARGETS=%X64_FILES%"
if "%choice%"=="2" set "TARGETS=%X86_FILES%"
if "%choice%"=="3" set "TARGETS=%X64_FILES% %X86_FILES%"
if defined TARGETS goto op_download
if "%choice%"=="4" goto quit

set "_m=[ERROR] %M_INVALID% 1-4"
call :say _m
timeout /t 2 >nul
goto menu

:: ============================================================
:: 3. オペレーション・ハンドラ
:: ============================================================
:op_download
echo.
set /a ok_count=0
set /a fail_count=0
for %%t in (%TARGETS%) do (
    for /f "tokens=1,2 delims=:" %%a in ("%%t") do call :download_file "%%a" "%%b"
)
echo -------------------------------------------
if %fail_count% equ 0 goto op_download.ok
set "_m=[WARNING] %M_FAILED_COUNT% %fail_count%"
call :say _m
call :say M_RETRY
pause
goto menu

:op_download.ok
set "_m=[SUCCESS] %M_ALL_READY%"
call :say _m
call :say M_COPY_FOLDER
pause
goto menu

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

:: ============================================================
:: 4. サブルーチン
:: ============================================================

:: --- 1ファイルを準備する (引数: ファイル名, SHA256)。結果は ok_count / fail_count に加算する ---
:download_file
set "DEST=%SCRIPT_DIR%%~1"
call :verify "%DEST%" "%~2"
if %errorlevel% equ 0 (
    echo  [SKIP]   %~1
    set /a ok_count+=1
    exit /b 0
)
:: 一致しない既存ファイルは Edge Remover.bat でも使われないため消しておく
del /f /q "%DEST%" >nul 2>&1

set "_m= [....]   %~1 - %M_DOWNLOADING%"
call :say _m
:: 途中で失敗しても壊れたファイルが残らないよう .part に落としてから置き換える
del /f /q "%DEST%.part" >nul 2>&1
powershell -noprofile -c "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; [Net.WebClient]::new().DownloadFile('%SRC_URL%/%~1', '%DEST%.part')" >nul 2>&1
if %errorlevel% neq 0 goto _download_file.fail
call :verify "%DEST%.part" "%~2"
if %errorlevel% neq 0 goto _download_file.fail
move /y "%DEST%.part" "%DEST%" >nul 2>&1
if %errorlevel% neq 0 goto _download_file.fail
echo  [OK]     %~1
set /a ok_count+=1
exit /b 0

:_download_file.fail
del /f /q "%DEST%.part" >nul 2>&1
echo  [FAILED] %~1
set /a fail_count+=1
exit /b 1

:: --- ファイルが存在し SHA256 が一致すれば 0 を返す (引数: パス, SHA256) ---
:verify
if not exist "%~1" exit /b 1
powershell -noprofile -c "Import-Module Microsoft.PowerShell.Utility; exit ((Get-FileHash -LiteralPath '%~1' -Algorithm SHA256).Hash.ToLower() -ne '%~2')" >nul 2>&1
exit /b %errorlevel%

:: --- メッセージ変数の内容を表示する (引数: 変数名)。記号を安全に表示するため、ここだけ遅延展開を有効にする ---
:say
setlocal enabledelayedexpansion
echo(!%~1!
endlocal
exit /b 0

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
:: 5. メッセージ (日本語 / English)。両方に同じ変数を定義する。! ^ " は使わない
:: ============================================================
:lang_ja
set "M_HEADER=   Edge Remover オフライン用ファイルの準備"
set "M_SAVE_TO=保存先:"
set "M_MENU1=64bit 用をダウンロード"
set "M_MENU2=32bit 用をダウンロード"
set "M_MENU3=64bit 用と 32bit 用の両方をダウンロード"
set "M_MENU4=終了"
set "M_PROMPT=番号を選択してください"
set "M_INVALID=無効な番号です。次の範囲で入力してください:"
set "M_DOWNLOADING=ダウンロード中..."
set "M_FAILED_COUNT=準備できなかったファイルの数:"
set "M_RETRY=ネット接続を確認して、もう一度実行してください。"
set "M_ALL_READY=すべてのファイルを準備しました。"
set "M_COPY_FOLDER=このフォルダごと、オフラインの PC にコピーしてください。"
exit /b 0

:lang_en
set "M_HEADER=   Edge Remover - Prepare Files for Offline Use"
set "M_SAVE_TO=Save to:"
set "M_MENU1=Download the 64-bit files"
set "M_MENU2=Download the 32-bit files"
set "M_MENU3=Download both the 64-bit and 32-bit files"
set "M_MENU4=Exit"
set "M_PROMPT=Select a number"
set "M_INVALID=Invalid number. Enter a number in this range:"
set "M_DOWNLOADING=downloading..."
set "M_FAILED_COUNT=Files that could not be prepared:"
set "M_RETRY=Check the network connection and run the tool again."
set "M_ALL_READY=All files are ready."
set "M_COPY_FOLDER=Copy this whole folder to the offline PC."
exit /b 0
