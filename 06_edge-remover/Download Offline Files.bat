@echo off
setlocal disabledelayedexpansion
title Edge Remover - Download Offline Files

:: 仕様: 06_edge-remover/README.md#オフライン用ファイルの事前ダウンロード
:: URL とハッシュは Edge Remover.bat・仕様の表・DOWNLOADS.txt と一致させる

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
echo    Edge Remover オフライン用ファイルの準備
echo ===========================================
echo  保存先: %SCRIPT_DIR%
echo -------------------------------------------
echo  [1] 64bit 用をダウンロード
echo      → setup.x64.exe / System.Data.SQLite.x64.dll
echo.
echo  [2] 32bit 用をダウンロード
echo      → setup.x86.exe / System.Data.SQLite.x86.dll
echo.
echo  [3] 64bit 用と 32bit 用の両方をダウンロード
echo.
echo  [4] 終了
echo -------------------------------------------
set "choice="
set /p choice="番号を選択してください (1-4): "

set "TARGETS="
if "%choice%"=="1" set "TARGETS=%X64_FILES%"
if "%choice%"=="2" set "TARGETS=%X86_FILES%"
if "%choice%"=="3" set "TARGETS=%X64_FILES% %X86_FILES%"
if defined TARGETS goto op_download
if "%choice%"=="4" goto end

echo [ERROR] 無効な番号です。1-4のいずれかを入力してください。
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
if %fail_count% equ 0 (
    echo [SUCCESS] すべてのファイルを準備しました。
    echo このフォルダごと、オフラインの PC にコピーしてください。
) else (
    echo [WARNING] %fail_count% 個のファイルを準備できませんでした。
    echo ネット接続を確認して、もう一度実行してください。
)
pause
goto menu

:end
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

echo  [....]   %~1 をダウンロード中...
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
