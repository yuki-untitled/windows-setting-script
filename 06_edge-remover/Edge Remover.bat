@echo off
setlocal disabledelayedexpansion
title Edge Remover

:: 仕様: 06_edge-remover/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en。表示は :say で行う)
:: 出典: ShadowWhisperer/Remove-MS-Edge (CC0 1.0) Batch/Both.bat, Edge.bat, Edge-Appx.bat @ 79146734
:: 注意: 埋め込み PowerShell コードが "!" を使うため enabledelayedexpansion は有効にしない

:: 32bit cmd から起動された場合は 64bit cmd で再実行する (WOW64 リダイレクトでパスがずれるため)
if defined PROCESSOR_ARCHITEW6432 "%WinDir%\SysNative\cmd.exe" /c ""%~f0" %*" & exit /b

:: ============================================================
:: 0. 表示言語とコードページ / 引数 (-lang と -debug は順不同)
:: ============================================================
call :init_lang %*

:: ============================================================
:: 1. 環境設定
:: ============================================================
set "SCRIPT_DIR=%~dp0"
set "DBG_LOG=%~dpn0_dbg.log"

set "ISSUE_NETWORK=3"
set "ISSUE_DOWNLOAD=4"
set "ISSUE_HASH=5"

:: 必要ファイルの取得元 (コミット固定。URL とハッシュは仕様の表・DOWNLOADS.txt と一致させる)
set "SRC_URL=https://raw.githubusercontent.com/ShadowWhisperer/Remove-MS-Edge/79146734e1b901d7709357bcb8c177475d672084/_Source"
set "WV2_GUID={F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}"

set "REG_USERS_PATH=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
set "REG_APPX_STORE=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore"
set "REG32_APPX_STORE=HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore"
set "LOC_APPREPO_DB=%AllUsersProfile%\Microsoft\Windows\AppRepository\StateRepository-Machine.srd"

:: ログレベル (仕様: 06_edge-remover/README.md#前提条件と制約)
if defined ARG_DEBUG (call :log_lvl.debug) else (call :log_lvl.none)

:: ============================================================
:: 2. 前提チェック (アーキテクチャ / 管理者権限)
:: ============================================================
if /i "%PROCESSOR_ARCHITECTURE%"=="AMD64" goto arch.amd64
if /i "%PROCESSOR_ARCHITECTURE%"=="x86" goto arch.x86
set "_m=[ERROR] %M_ARCH_UNSUPPORTED% %PROCESSOR_ARCHITECTURE%"
call :say _m
pause
goto quit

:arch.amd64
set "ARCH=x64"
set "x86ProgramsFolder=%ProgramFiles(x86)%"
set "SETUP_HASH=0950336e0d633eb645e0cf66780d2102a182caa184264d4f62146fe229f636e7"
set "SQLITE_HASH=1b3742c5bd1b3051ae396c6e62d1037565ca0cbbedb35b460f7d10a70c30376f"
goto arch.done

:arch.x86
set "ARCH=x86"
set "x86ProgramsFolder=%ProgramFiles%"
set "SETUP_HASH=97935c67fe17c388cff6c498b565130f9262ea9518150303fff08576c67cfd9d"
set "SQLITE_HASH=845f7cbae72cf0a09a7f8740029ea9a15cb3a51c0b883b67b6ff1fc15fb26729"
goto arch.done

:arch.done
openfiles >nul 2>&1
if %errorlevel% equ 0 goto admin.ok
set "_m=[ERROR] %M_NEED_ADMIN%"
call :say _m
pause
goto quit

:admin.ok
:: AppX のユーザー単位の後処理は実行アカウントが対象
for /f "skip=1 tokens=1,2 delims=," %%a in ('whoami /user /fo csv') do set "USER_SID=%%~b"
echo [env] ARCH: %ARCH%; USER_SID: %USER_SID%; x86ProgramsFolder: %x86ProgramsFolder%; UI_LANG: %UI_LANG% %bat_dbg%

:: ============================================================
:: 3. メインメニュー
:: ============================================================
:menu
cls
echo ===========================================
call :say M_HEADER
echo ===========================================
set "_m= [1] %M_MENU1%"
call :say _m
set "_m=     %M_MENU1_NOTE%"
call :say _m
echo.
set "_m= [2] %M_MENU2%"
call :say _m
set "_m=     %M_MENU2_NOTE%"
call :say _m
echo.
set "_m= [3] %M_MENU3%"
call :say _m
set "_m=     %M_MENU3_NOTE%"
call :say _m
echo.
set "_m= [4] %M_MENU4%"
call :say _m
echo -------------------------------------------
set "_m= %M_WARN_IRREVERSIBLE%"
call :say _m
echo -------------------------------------------
set "choice="
set /p choice="%M_PROMPT% (1-4): "

if "%choice%"=="1" goto op_edge
if "%choice%"=="2" goto op_both
if "%choice%"=="3" goto op_appx
if "%choice%"=="4" goto quit

set "_m=[ERROR] %M_INVALID% 1-4"
call :say _m
timeout /t 2 >nul
goto menu

:: ============================================================
:: 4. オペレーション・ハンドラ
:: ============================================================
:: 仕様: 06_edge-remover/README.md#モード別の削除対象
:op_edge
set "MODE_NAME=%M_MODE_EDGE%"
set "DO_EDGE=1"
set "DO_WEBVIEW=0"
goto confirm

:op_both
set "MODE_NAME=%M_MODE_BOTH%"
set "DO_EDGE=1"
set "DO_WEBVIEW=1"
goto confirm

:op_appx
set "MODE_NAME=%M_MODE_APPX%"
set "DO_EDGE=0"
set "DO_WEBVIEW=0"
goto confirm

:confirm
echo.
set "_m=%M_CONFIRM_TARGET% %MODE_NAME%"
call :say _m
set "answer="
set /p answer="%M_CONFIRM% (Y/N): "
if /i not "%answer%"=="Y" goto menu

echo.
call :remove_edge
if %errorlevel% neq 0 goto op_failed
echo -------------------------------------------
set "_m=[SUCCESS] %M_DONE% %MODE_NAME%"
call :say _m
call :say M_DONE_NOTE
pause
goto menu

:op_failed
echo -------------------------------------------
set "_m=[ERROR] %M_ABORTED%"
call :say _m
pause
goto menu

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

:: ============================================================
:: 5. 削除処理 (DO_EDGE / DO_WEBVIEW で対象を切り替える)
:: ============================================================
:remove_edge
setlocal
echo [remove_edge()] DO_EDGE: %DO_EDGE%; DO_WEBVIEW: %DO_WEBVIEW% %bat_dbg%
%stp_dbg_rst%

set "has_net=0"
ipconfig | find "IPv" >nul 2>&1
if %errorlevel% equ 0 set "has_net=1"
echo has network: %has_net% %bat_dbg%

:: --- 5-1. 必要ファイルの準備 (仕様: 06_edge-remover/README.md#必要なファイルの取得) ---
call :say M_STEP_PREPARE
if "%DO_EDGE%%DO_WEBVIEW%"=="00" goto prepare.sqlite
call :file_obtain "setup.%ARCH%.exe" "%SETUP_HASH%" "file_setup" %bat_log%
if %errorlevel% neq 0 goto prepare.fail

:prepare.sqlite
call :file_obtain "System.Data.SQLite.%ARCH%.dll" "%SQLITE_HASH%" "file_SQLite_loc" %bat_log%
if %errorlevel% neq 0 goto prepare.fail

REM Add-Type は "System.Data.SQLite.dll" の名前でないと読み込めないため、アーキ名なしのハードリンクを作る
for %%i in ("%file_SQLite_loc%") do set "file_SQLite=%%~dpiSystem.Data.SQLite.dll"
del /f /q "%file_SQLite%" %bat_log%
fsutil hardlink create "%file_SQLite%" "%file_SQLite_loc%" %bat_log%
echo file_setup: "%file_setup%"; file_SQLite: "%file_SQLite%" %bat_dbg%
goto prepare.done

:prepare.fail
set "rc=%errorlevel%"
set "_m=[ERROR] %M_PREPARE_FAIL% %errorinfo%"
call :say _m
exit /b %rc%

:prepare.done

:: --- 5-2. AppX パッケージの列挙 (Edge のアンインストールでパッケージも消えるため先に取得) ---
set "pkgs_pattern=*microsoftedge*"
set "pkgs_list="
for /f "delims=" %%p in ('powershell -noprofile -c "$pkgs='';foreach($pkg in (Get-AppxPackage -AllUsers).Where({$_.PackageFullName -like $env:pkgs_pattern})){$pkgs+=' '+[int]$pkg.NonRemovable+$pkg.PackageFullName}$pkgs.Trim()"') do (
	set "pkgs_list=%%~p"
)
echo pkgs_list: "%pkgs_list%" %bat_dbg%

:: --- 5-3. アンインストール ---
if "%DO_EDGE%"=="0" goto uninstall.edge.done
call :say M_STEP_UNINSTALL_EDGE
where "%x86ProgramsFolder%\Microsoft\Edge\Application:*" %bat_log%
if %errorlevel% neq 0 goto uninstall.edge.done
taskkill /im MicrosoftEdgeUpdate.exe /f /t %bat_log%
start /w "" "%file_setup%" --uninstall --system-level --force-uninstall %stp_dbg_arg% %bat_log%
%stp_dbg_get%
:uninstall.edge.done

if "%DO_WEBVIEW%"=="0" goto uninstall.webview.done
call :say M_STEP_UNINSTALL_WV2
taskkill /im msedgewebview2.exe /f /t %bat_log%
where "%x86ProgramsFolder%\Microsoft\EdgeWebView\Application:*" %bat_log%
if %errorlevel% neq 0 goto uninstall.webview.evergreen
start /w "" "%file_setup%" --uninstall --msedgewebview --system-level --force-uninstall %stp_dbg_arg% %bat_log%
%stp_dbg_get%

:uninstall.webview.evergreen
if not exist "%LOCALAPPDATA%\Microsoft\EdgeWebView\Application\" goto uninstall.webview.done
call :say M_STEP_UNINSTALL_WV2_USER
for /f "delims=" %%d in ('dir /b /ad "%LOCALAPPDATA%\Microsoft\EdgeWebView\Application" 2^>NUL') do (
	if exist "%LOCALAPPDATA%\Microsoft\EdgeWebView\Application\%%~d\Installer\setup.exe" (
		start /w "" "%LOCALAPPDATA%\Microsoft\EdgeWebView\Application\%%~d\Installer\setup.exe" --uninstall --msedgewebview --force-uninstall %stp_dbg_arg% %bat_log%
		%stp_dbg_get%
	)
)
:uninstall.webview.done

call :say M_STEP_APPX
set "reg_SFT_paths_scn="
set "reg_CLS_paths_scn="
REM Registry locations for scan and remove appx keys, max length after batch vars expanding - 8167(8191 - 24; 24 - "set "reg_???_paths_scn="")
REM delimiter is \\, any other chars is allowed in key name; values can contains even backslash
REM scan is recursive and searches for keys, which names matches two patterns: PackageName_* and *_PublisherId
REM reg_SFT_paths_scn - is only for keys located under HIVE\SOFTWARE key (HIVE\SOFTWARE\ part should be excluded from path)
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\SecurityManager\CapAuthz\ApplicationsEx"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows\CurrentVersion\AppHost\IndexedDB"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows\CurrentVersion\PushNotifications\Backup"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\Capabilities"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore"
set "reg_SFT_paths_scn=%reg_SFT_paths_scn%\\Microsoft\Windows NT\CurrentVersion\BackgroundModel\PreInstallTasks\RequireReschedule"
REM reg_CLS_paths_scn - is only for keys located under HIVE\SOFTWARE\Classes key (HIVE\SOFTWARE\Classes\ part should be excluded from path)
set "reg_CLS_paths_scn=%reg_CLS_paths_scn%\\ActivatableClasses\Package"
set "reg_CLS_paths_scn=%reg_CLS_paths_scn%\\Extensions\ContractId"
set "reg_CLS_paths_scn=%reg_CLS_paths_scn%\\Local Settings\MrtCache"
set "reg_CLS_paths_scn=%reg_CLS_paths_scn%\\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\PolicyCache"
set "reg_CLS_paths_scn=%reg_CLS_paths_scn%\\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData"
call :appx_unlock_and_delete %bat_log%

:: --- 5-4. 残存物の削除 ---
if "%DO_EDGE%"=="0" goto cleanup.edge.done
call :say M_STEP_CLEAN_EDGE
rd /s /q "%x86ProgramsFolder%\Microsoft\Edge" %bat_log%
if "%DO_WEBVIEW%"=="1" rd /s /q "%x86ProgramsFolder%\Microsoft\EdgeCore" %bat_log%
if "%DO_WEBVIEW%"=="0" call :edgecore_cleanup %bat_log%
rd /s /q "%x86ProgramsFolder%\Microsoft\EdgeUpdate" %bat_log%
rd /s /q "%x86ProgramsFolder%\Microsoft\Temp" %bat_log%
rd /s /q "%AllUsersProfile%\Microsoft\EdgeUpdate" %bat_log%

for /f "tokens=1 delims=," %%n in ('schtasks /query /fo csv') do ( call :task_remove "%%~n" %bat_log% )

for %%n in (edgeupdate edgeupdatem microsoftedgeelevationservice) do ( call :service_remove "%%~n" %bat_log% )

for /f "skip=2 tokens=2*" %%c in ('reg query "%REG_USERS_PATH%" /v Public') do ( call :user_lnks_remove_by_path "%%~d" %bat_log% )
del /f /q "%AllUsersProfile%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" %bat_log%
for /f "skip=2 tokens=2*" %%c in ('reg query "%REG_USERS_PATH%" /v Default') do (
	call :user_lnks_remove_by_path "%%~d" %bat_log%
	call :user_reg_cleanup .DEFAULT "%%~d" %bat_log%
)
for /f "skip=1 tokens=7 delims=\" %%k in ('reg query "%REG_USERS_PATH%" /k /f "*"') do ( call :user_cleanup_by_sid %%k %bat_log% )
:cleanup.edge.done

if "%DO_WEBVIEW%"=="0" goto cleanup.webview.done
call :say M_STEP_CLEAN_WV2
rd /s /q "%x86ProgramsFolder%\Microsoft\EdgeWebView" %bat_log%
:cleanup.webview.done

call :say M_STEP_CLEAN_APPX
for /d %%d in ("%SystemRoot%\SystemApps\Microsoft.MicrosoftEdge*") do (
	echo dir: "%%~d" %bat_dbg%
	takeown /f "%%~d" /r /d y %bat_dbg%
	icacls "%%~d" /grant "%UserName%:F" /t /c %bat_dbg%
	rd /s /q "%%~d" %bat_log%
)
for /d %%d in ("%ProgramFiles%\WindowsApps\Microsoft.MicrosoftEdge*") do (
	echo dir: "%%~d" %bat_dbg%
	takeown /f "%%~d" /r /d y %bat_dbg%
	icacls "%%~d" /grant "%UserName%:F" /t /c %bat_dbg%
	rd /s /q "%%~d" %bat_log%
)

:: --- 5-5. 追加データ (レジストリ / System32) ---
if "%DO_EDGE%"=="0" goto extra.done
call :say M_STEP_EXTRA

REM WebView2 を残すモードでは、EdgeUpdate ごと消える WebView2 の登録情報を退避して後で戻す
set "wv2_bak_wow=%TEMP%\edge-remover_wv2_wow.reg"
set "wv2_bak_native=%TEMP%\edge-remover_wv2_native.reg"
del /f /q "%wv2_bak_wow%" "%wv2_bak_native%" %bat_log%
if "%DO_WEBVIEW%"=="1" goto extra.registry
reg export "HKLM\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\%WV2_GUID%" "%wv2_bak_wow%" /y %bat_log%
reg export "HKLM\SOFTWARE\Microsoft\EdgeUpdate\Clients\%WV2_GUID%" "%wv2_bak_native%" /y %bat_log%

:extra.registry
reg delete "HKLM\SOFTWARE\Classes\AppID\MicrosoftEdgeUpdate.exe" /f %bat_log%
reg delete "HKLM\SOFTWARE\Classes\AppID\{1FCBE96C-1697-43AF-9140-2897C7C69767}" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\Active Setup\Installed Components\{9459C573-B17A-45AE-9F64-1857B5D58CEE}" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\Edge" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\MicrosoftEdge" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MicrosoftEdgeUpdate.exe" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\Internet Explorer\EdgeDebugActivation" /f %bat_log%
reg delete "HKLM\SOFTWARE\Microsoft\Internet Explorer\EdgeIntegration" /f %bat_log%
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Edge" /f %bat_log%
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate" /f %bat_log%
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\MicrosoftEdge" /f %bat_log%

REM Keys for TakeOwn+FullControl and deleting, max length after batch vars expanding - 8167; delimiter is \\
set "reg_HKLM_keys_del="
set "reg_HKLM_keys_del=%reg_HKLM_keys_del%\\SOFTWARE\Microsoft\Windows\CurrentVersion\MicrosoftEdge"
set "reg_HKLM_keys_del=%reg_HKLM_keys_del%\\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\MicrosoftEdge"
set "reg_HKLM_keys_del=%reg_HKLM_keys_del%\\SOFTWARE\Microsoft\WindowsRuntime\Server\Windows.Internal.WebRuntime.BCHostServer"
set "reg_HKLM_keys_del=%reg_HKLM_keys_del%\\SOFTWARE\Microsoft\WindowsRuntime\Server\Windows.Internal.WebRuntime.ContentProcessServer"
set "reg_HKLM_keys_del=%reg_HKLM_keys_del%\\SOFTWARE\Microsoft\WindowsRuntime\Server\Windows.Internal.WebRuntime.F12Server"
call :reg_HKLM_keys_access_and_delete %bat_log%

if exist "%wv2_bak_wow%" reg import "%wv2_bak_wow%" %bat_log%
if exist "%wv2_bak_native%" reg import "%wv2_bak_native%" %bat_log%
del /f /q "%wv2_bak_wow%" "%wv2_bak_native%" %bat_log%

for %%f in ("%SystemRoot%\System32\MicrosoftEdge*.exe") do (
	echo file: "%%~f" %bat_dbg%
	takeown /f "%%~f" %bat_log%
	icacls "%%~f" /grant "%UserName%:F" /c %bat_log%
	del /f /q "%%~f" %bat_log%
)
:extra.done

:: --- 5-6. 後片付け (一時リンクの削除) ---
del /f /q "%file_SQLite%" %bat_log%
echo [remove_edge().done] %bat_dbg%
exit /b 0

:: ============================================================
:: 6. サブルーチン
:: ============================================================

:: --- ログレベル: 通常 (ログファイルを作らない) ---
:log_lvl.none
set "bat_log=>NUL 2>&1"
set "bat_dbg=>NUL 2>&1"
set "cll_dbg=>NUL 2>&1"
set "psl_dbg=*^^^>$null"
set "stp_dbg_arg="
set "stp_dbg_get="
set "stp_dbg_rst="
exit /b 0

:: --- ログレベル: -debug (DBG_LOG にすべて書き出す。Edge アンインストーラのログも取り込む) ---
:log_lvl.debug
set "bat_log=>>"%DBG_LOG%" 2>&1"
set "bat_dbg=>>"%DBG_LOG%" 2>&1"
set "cll_dbg="
set "psl_dbg="
set "stp_dbg_arg=--verbose-logging"
set "stp_dbg_get=type "%Temp%\msedge_installer.log" %bat_dbg% & type NUL>"%Temp%\msedge_installer.log""
set "stp_dbg_rst=type NUL>"%Temp%\msedge_installer.log""
echo Edge Remover debug log %date% %time% >"%DBG_LOG%"
exit /b 0

:: --- 必要ファイルの取得 (引数: ファイル名, SHA256, 結果のフルパスを返す変数名) ---
:: 仕様: 06_edge-remover/README.md#必要なファイルの取得
:file_obtain
echo [file_obtain()] "%~1" %cll_dbg%
set "file_path=%SCRIPT_DIR%%~1"
call :_file_verify "%~2" && goto _file_obtain.ok
set "file_path=%TEMP%\%~1"
call :_file_verify "%~2" && goto _file_obtain.ok

if "%has_net%"=="0" goto _file_obtain.net.fail
echo download: "%SRC_URL%/%~1" %cll_dbg%
powershell -noprofile -c "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; [Net.WebClient]::new().DownloadFile('%SRC_URL%/%~1', '%file_path%')"
if %errorlevel% neq 0 goto _file_obtain.download.fail
call :_file_verify "%~2" || goto _file_obtain.hash.fail

:_file_obtain.ok
echo found: "%file_path%" %cll_dbg%
set "%~3=%file_path%"
exit /b 0

:_file_obtain.net.fail
set "errorinfo=%~1: %M_ERR_NET%"
exit /b %ISSUE_NETWORK%

:_file_obtain.download.fail
set "errorinfo=%~1: %M_ERR_DOWNLOAD%"
exit /b %ISSUE_DOWNLOAD%

:_file_obtain.hash.fail
del /f /q "%file_path%"
set "errorinfo=%~1: %M_ERR_HASH%"
exit /b %ISSUE_HASH%

:: --- file_path のファイルが存在し SHA256 が一致すれば 0 を返す (引数: SHA256) ---
:_file_verify
if not exist "%file_path%" exit /b 1
powershell -noprofile -c "Import-Module Microsoft.PowerShell.Utility; exit ((Get-FileHash -LiteralPath '%file_path%' -Algorithm SHA256).Hash.ToLower() -ne '%~1')"
exit /b %errorlevel%

REM EdgeCore holds the actual Edge/WebView2 engine binaries: each installed
REM version (Edge browser and/or WebView2 Runtime) gets its own subfolder there.
REM This script does not touch WebView2, but a blanket "rd /s /q" on EdgeCore
REM deletes WebView2's active engine files too, breaking it (and anything
REM depending on it, e.g. Windows Search, many Electron/embedded-browser apps).
REM Only delete subfolders that do not match the currently registered WebView2
REM Runtime version.
:edgecore_cleanup
echo [edgecore_cleanup()] %cll_dbg%
if not exist "%x86ProgramsFolder%\Microsoft\EdgeCore" goto _edgecore_cleanup.end

set "webview2_ver="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" /v pv 2^>NUL ^| findstr /i "REG_SZ"') do set "webview2_ver=%%b"
if not defined webview2_ver (
	for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" /v pv 2^>NUL ^| findstr /i "REG_SZ"') do set "webview2_ver=%%b"
)
if not defined webview2_ver (
	for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft EdgeWebView" /v DisplayVersion 2^>NUL ^| findstr /i "REG_SZ"') do set "webview2_ver=%%b"
)
if not defined webview2_ver (
	for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft EdgeWebView" /v DisplayVersion 2^>NUL ^| findstr /i "REG_SZ"') do set "webview2_ver=%%b"
)
echo webview2_ver: "%webview2_ver%" %cll_dbg%

REM If unknown in-use version, don't delete anything.
if not defined webview2_ver (
	echo webview2_ver not found - skipping EdgeCore cleanup to avoid breaking WebView2 %cll_dbg%
	goto _edgecore_cleanup.end
)

for /d %%d in ("%x86ProgramsFolder%\Microsoft\EdgeCore\*") do (
	if /i not "%%~nxd" equ "%webview2_ver%" (
		echo removing: "%%~d" %cll_dbg%
		rd /s /q "%%~d" %cll_dbg%
	) else (
		echo keeping ^(in use by WebView2^): "%%~d" %cll_dbg%
	)
)
REM remove the now-empty parent folder; fails silently (as intended) if WebView2's subfolder is still there
rd "%x86ProgramsFolder%\Microsoft\EdgeCore" 2>NUL

:_edgecore_cleanup.end
echo [edgecore_cleanup().end] %cll_dbg%
exit /b 0


REM remove task by name if name match pattern
:task_remove
set "task_name=%~1"
if "%task_name:~0,1%" neq "\" goto _task_remove.end
if /i "%task_name:\MicrosoftEdge=%" equ "%task_name%" goto _task_remove.end
echo [task_remove()] "%task_name%" %cll_dbg%
schtasks /end /tn "%task_name%"
schtasks /delete /tn "%task_name%" /f
del /f /q "%SystemRoot%\System32\Tasks%task_name%"
echo [task_remove().end] %cll_dbg%

:_task_remove.end
exit /b 0


REM remove service by name
:service_remove
echo [service_remove()] "%~1" %cll_dbg%
sc stop "%~1"
if %errorlevel% equ 1060 goto _service_remove.end
sc delete "%~1"
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\%~1" /f
echo service removed %cll_dbg%

:_service_remove.end
echo [service_remove().end] %cll_dbg%
exit /b 0


REM retrieve location of user profile by user SID
REM call shortcuts removing
REM call cleanup of user registry
:user_cleanup_by_sid
echo [user_cleanup_by_sid()] "%1" %cll_dbg%
if /i "%1" equ "S-1-5-18" goto _user_cleanup_by_sid.end
if /i "%1" equ "S-1-5-19" goto _user_cleanup_by_sid.end
if /i "%1" equ "S-1-5-20" goto _user_cleanup_by_sid.end

echo accepted %cll_dbg%
for /f "skip=2 tokens=2*" %%c in ('reg query "%REG_USERS_PATH%\%1" /v ProfileImagePath') do ( set "profile_path=%%~d" )
call :user_lnks_remove_by_path "%profile_path%"
call :user_reg_cleanup %1 "%profile_path%"

:_user_cleanup_by_sid.end
echo [user_cleanup_by_sid().end] %cll_dbg%
exit /b 0

REM remove shortcuts from several locations of user profile
:user_lnks_remove_by_path
echo [user_lnks_remove_by_path()] "%~1" %cll_dbg%
del /f /q "%~1\Desktop\edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\edge.lnk"
del /f /q "%~1\Desktop\Microsoft Edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\Microsoft Edge.lnk"
del /f /q "%~1\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\Microsoft Edge.lnk"

echo [user_lnks_remove_by_path().end] %cll_dbg%
exit /b 0

REM remove some registry keys
REM arguments: user SID and user profile dir path in this exact order
:user_reg_cleanup
echo [user_reg_cleanup()] %cll_dbg%
echo   SID:  "%1" %cll_dbg%
echo   path: "%~2" %cll_dbg%

echo prepare main hive %cll_dbg%
REM 仕様: 06_edge-remover/README.md#前提条件と制約 (読み込んだハイブは処理後に解放する)
set "hive_loaded="
reg query "HKU\%1" /ve
if %errorlevel% neq 0 reg load "HKU\%1" "%~2\NTUSER.DAT" && set "hive_loaded=HKU\%1"
if %errorlevel% neq 0 echo main hive load fail %cll_dbg% & goto _user_reg_cleanup.sft.done
echo main hive ready %cll_dbg%

echo cleanup main hive %cll_dbg%
reg delete "HKU\%1\SOFTWARE\Microsoft\Edge" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\EdgeUpdate" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\MicrosoftEdge" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MicrosoftEdgeUpdate.exe" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Internet Explorer\EdgeDebugActivation" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Internet Explorer\EdgeIntegration" /f
reg delete "HKU\%1\SOFTWARE\WOW6432Node\Microsoft\Edge" /f
reg delete "HKU\%1\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate" /f
reg delete "HKU\%1\SOFTWARE\WOW6432Node\Microsoft\MicrosoftEdge" /f

reg delete "HKU\%1\SOFTWARE\Microsoft\Windows\Shell\Associations\UrlAssociations\microsoft-edge" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Windows\Shell\Associations\UrlAssociations\microsoft-edge-holographic" /f

REM for current user require explorer restart
reg delete "HKU\%1\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Taskband" /v "FavoritesRemovedChanges" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Taskband" /v "FavoritesVersion" /f
reg delete "HKU\%1\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Taskband" /v "FavoritesChanges" /f

:_user_reg_cleanup.sft.done
if defined hive_loaded reg unload "%hive_loaded%"
set "hive_loaded="
echo [user_reg_cleanup().sft.done] %cll_dbg%

REM for user profiles "SOFTWARE\Classes" is a symlink, for internal profiles it's a real key
REM usually symlinks created by windows after hive load
REM but it's a bit complicated process(especially for batch) and not worth it here (i can talk!)
echo probing "SOFTWARE\Classes" %cll_dbg%
set "cls_path=%1\SOFTWARE\Classes"
reg query "HKU\%cls_path%" /ve
if %errorlevel% equ 0 goto _user_reg_cleanup.cls.ready

echo prepare classes hive %cll_dbg%
set "cls_path=%1_Classes"
reg query "HKU\%cls_path%" /ve
REM location of user classes hive can be altered by user
if %errorlevel% neq 0 reg load "HKU\%cls_path%" "%~2\AppData\Local\Microsoft\Windows\UsrClass.dat" && set "hive_loaded=HKU\%cls_path%"
if %errorlevel% neq 0 echo classes hive load fail %cll_dbg% & goto _user_reg_cleanup.cls.done

:_user_reg_cleanup.cls.ready
echo classes hive ready %cll_dbg%

echo cleanup classes hive %cll_dbg%
reg delete "HKU\%cls_path%\microsoft-edge" /f
reg delete "HKU\%cls_path%\microsoft-edge-holographic" /f

:_user_reg_cleanup.cls.done
if defined hive_loaded reg unload "%hive_loaded%"
set "hive_loaded="
echo [user_reg_cleanup().cls.done] %cll_dbg%

echo [user_reg_cleanup().end] %cll_dbg%
exit /b 0



REM =====  PowerShell(psl) based complex functions  =====

REM psl code passed via stdin
REM code length should not exceed 8146 chars after batch vars expanding(8191 - 5 - 40; 5 - "echo "; 40 - call of psl?)
REM batch escape chars(^) and new lines(\r\n; unless escaped _properly_) not counts
REM to be continued, line must ends with ^ . first char of the next line will be escaped!
REM when next line starts with escaping of another char remove one ^
REM when next line starts with double quoted string, percent or ^(cuz empty) put space or semicolon ahead
REM in the end this is a single line! put ; where command(line) ends and be careful with one-line comment
REM in-code char escaping(for passing to psl via stdin from batch; do not confuse with batch nor psl levels):
REM anywhere: % as %% ; ^ as ^^^^ ; & as ^^^& ; < as ^^^< ; > as ^^^> ; | as ^^^| ; " as ^^^" (unpaired only)
REM between double quotes: % as %% ; " as "" (simplification, resolves psl escaping as well); rest not required
REM https://ss64.com/nt/syntax-esc.html

REM most(or all) of the functions here have no own arguments and simply checks env-vars, prepared for psl code
REM env-vars used to shorts psl code since they are easily accessible from it as from child process


REM get access and delete registry keys in HKLM hive
REM keys for TakeOwn+FullControl ONLY should be in reg_HKLM_keys_acs var
REM keys that also should be deleted - in reg_HKLM_keys_del var
REM DO NOT pass keys with values at tail
REM TakeOwn+FullControl operation may fails, but removing attempt will be made anyway
:reg_HKLM_keys_access_and_delete
echo [reg_HKLM_keys_access_and_delete()] %cll_dbg%
if defined reg_HKLM_keys_acs goto _reg_HKLM_keys_access_and_delete.psl
if not defined reg_HKLM_keys_del goto _reg_HKLM_keys_access_and_delete.end
:_reg_HKLM_keys_access_and_delete.psl
echo [reg_HKLM_keys_access_and_delete().psl] %cll_dbg%
echo ;^
if ($env:reg_HKLM_keys_acs) { $key_paths_acs = $env:reg_HKLM_keys_acs.Trim().Split([string[]]"\\", [StringSplitOptions]::RemoveEmptyEntries) }^
if ($env:reg_HKLM_keys_del) { $key_paths_del = $env:reg_HKLM_keys_del.Trim().Split([string[]]"\\", [StringSplitOptions]::RemoveEmptyEntries) }^
$key_paths_acs += $key_paths_del;^
if (!$key_paths_acs) { exit }^
$user_ident = [System.Security.Principal.NTAccount]$env:UserName;^
$access_rule = [System.Security.AccessControl.RegistryAccessRule]::new($user_ident, 0xF003F, 3, 0, 0);^
$hive_HKLM = [Microsoft.Win32.Registry]::LocalMachine;^
$ntdll = Add-Type -Member '[DllImport("ntdll.dll")] public static extern int RtlAdjustPrivilege(uint p, bool e, bool t, ref bool l);' -Name NtDll -PassThru;^
$lp = 0; $tgl_rslt = $ntdll::RtlAdjustPrivilege(9, 1, 0, [ref]$lp);^
;^
if ($tgl_rslt -eq 0) {^
	"accessing"%psl_dbg%;^
	foreach ($key_path in $key_paths_acs) {^
		$key_path%psl_dbg%;^
		$key_obj = $hive_HKLM.OpenSubKey($key_path, 2, 0x80000);^
		if (!$key_obj) { "key not found"%psl_dbg%; continue };^
		^
		($acl = $key_obj.GetAccessControl()).SetOwner($user_ident);^
		$key_obj.SetAccessControl($acl);^
		$acl.AddAccessRule($access_rule);^
		$key_obj.SetAccessControl($acl);^
		$key_obj.Close();^
	}^
	$ntdll::RtlAdjustPrivilege(9, $lp, 0, [ref]$lp);^
} else { "TakeOwnership enabling failed (0x{0:x8}); attempt to remove anyway" -f $tgl_rslt%psl_dbg% }^
;"removing"%psl_dbg%;^
foreach ($key_path in $key_paths_del) { $key_path%psl_dbg%; $hive_HKLM.DeleteSubKeyTree($key_path) }^
;| powershell -noprofile - 

:_reg_HKLM_keys_access_and_delete.end
echo [reg_HKLM_keys_access_and_delete().end] %cll_dbg%
exit /b 0


REM unlock and delete all packages from the list
REM list should be in pkgs_list var
REM System.Data.SQLite.dll should be ready to use
:appx_unlock_and_delete
echo [appx_unlock_and_delete()] %cll_dbg%
if not defined pkgs_list goto _appx_unlock_and_delete.end
:_appx_unlock_and_delete.psl
echo [appx_unlock_and_delete().psl] %cll_dbg%
echo function main() {^
	$pkgs = $env:pkgs_list.Split(' ', [StringSplitOptions]::RemoveEmptyEntries);^
	if ($pkgs.Count -eq 0) { "empty packages list"%psl_dbg%; return }^
	$locked_pkgs, $pkgs = $pkgs.Where({$_[0] -eq '1'}, 'Split');^
	$locked_pkgs = $locked_pkgs.ForEach({$_.Substring(1)});^
	$pkgs = $pkgs.ForEach({$_.Substring(1)});^
	^
	if ($env:reg_SFT_paths_scn) { $reg_sft_paths_scn = $env:reg_SFT_paths_scn.Trim().Split([string[]]"\\", [StringSplitOptions]::RemoveEmptyEntries) }^
	if ($env:reg_CLS_paths_scn) { $reg_cls_paths_scn = $env:reg_CLS_paths_scn.Trim().Split([string[]]"\\", [StringSplitOptions]::RemoveEmptyEntries) }^
	if ($reg_sft_paths_scn -or $reg_cls_paths_scn) {^
		$usids_exclude = @('S-1-5-18', 'S-1-5-19', 'S-1-5-20');^
		$reg_usrs_hives = (reg query "$env:REG_USERS_PATH" /k /f "*").ForEach({$_.Substring($_.LastIndexOf('\')+1)}).Where({$_.StartsWith('S-1-') -and -not $usids_exclude.Contains($_)});^
		$reg_sft_hives = ($reg_usrs_hives.ForEach({"HKU\$_\SOFTWARE\"})) + @('HKU\.DEFAULT\SOFTWARE\', 'HKLM\SOFTWARE\');^
		$reg_cls_hives = ($reg_usrs_hives.ForEach({"HKU\$_`_Classes\"})) + @('HKU\.DEFAULT\SOFTWARE\Classes\', 'HKLM\SOFTWARE\Classes\');^
	}^
	^
	if ($locked_pkgs.Count -gt 0) {^
		Add-Type -Path $env:file_SQLite;^
		$attempts = 3; $rslt = $false;^
		while ($attempts) { --$attempts; Unlock-Packages $locked_pkgs ([ref]$rslt); if ($rslt) { break }; Start-Sleep 3 }^
		if ($rslt) { $pkgs += $locked_pkgs } else { "package(s) still locked, exclude:`n" + ($locked_pkgs -join "`n")%psl_dbg% }^
	}^
	^
	"removing"%psl_dbg%;^
	foreach ($pkg in $pkgs) {^
		"package: $pkg`nremove"%psl_dbg%;^
		Remove-AppxPackage -Package $pkg -User $env:USER_SID;^
		Remove-AppxPackage -Package $pkg -AllUsers;^
		^
		$pkg_parts = $pkg.Split('_');^
		foreach ($reg_sft_hive in $reg_sft_hives) { reg delete "$reg_sft_hive`Microsoft\UserData\UninstallTimes" /v "$($pkg_parts[0])_$($pkg_parts[4])" /f }^
		RegCleanup-Package($pkg_parts);^
		$edge_chnl_pos = $pkg_parts[0].IndexOf('.MicrosoftEdge.');^
		if ($edge_chnl_pos -ge 0) {^
			"cleanup of base package"%psl_dbg%;^
			$pkg_parts[0] = $pkg_parts[0].Substring(0, $edge_chnl_pos + 14);^
			RegCleanup-Package $pkg_parts;^
		}^
		^
		"deprovision"%psl_dbg%;^
		reg add "$env:REG_APPX_STORE\EndOfLife\$env:USER_SID\$pkg" /f;^
		reg add "$env:REG_APPX_STORE\EndOfLife\S-1-5-18\$pkg" /f;^
		reg add "$env:REG_APPX_STORE\Deprovisioned\$pkg" /f;^
		^
		"package removed"%psl_dbg%;^
	}^
}^
function Unlock-Packages($pkgs, [ref]$rslt) {^
	"[Unlock-Packages()]`nstopping services"%psl_dbg%;^
	$rslt.Value = $false;^
	Stop-Service StateRepository -Force;^
	^
	"acessing db files"%psl_dbg%;^
	takeown /f "$env:LOC_APPREPO_DB";^
	takeown /f "$env:LOC_APPREPO_DB`-shm";^
	takeown /f "$env:LOC_APPREPO_DB`-wal";^
	icacls "$env:LOC_APPREPO_DB*" /grant "$env:UserName`:F" /c;^
	^
	"unlocking"%psl_dbg%;^
	$con = [System.Data.SQLite.SQLiteConnection]::new("Data Source=$env:LOC_APPREPO_DB");^
	$con.Open();^
	$cmd = $con.CreateCommand();^
	$cmd.CommandText = "SELECT name,sql FROM sqlite_master WHERE type='trigger' AND tbl_name='Package' AND name LIKE'%%AFTER%%' AND name LIKE'%%UPDATE%%'";^
	$res = $cmd.ExecuteReader();^
	$trgs = @{};^
	while ($res.Read()) { $trgs[$res.GetString(0)] = $res.GetString(1) } $res.Close();^
	^
	try {^
		foreach ($trg_name in $trgs.Keys) { $cmd.CommandText = "DROP TRIGGER $trg_name"; $cmd.ExecuteNonQuery() }^
		foreach ($pkg in $pkgs) {^
			"package: $pkg"%psl_dbg%;^
			$cmd.CommandText = "UPDATE Package SET IsInbox=0 WHERE PackageFullName='$pkg'"; $cmd.ExecuteNonQuery();^
			reg delete "$env:REG_APPX_STORE\InboxApplications\$pkg" /f;^
		}^
		foreach ($trg_query in $trgs.Values) { $cmd.CommandText = $trg_query; $cmd.ExecuteNonQuery() }^
		"unlocked"%psl_dbg%;^
		$rslt.Value = $true^
	}^
	catch { $_%psl_dbg%; "unlocking failed"%psl_dbg% }^
	^
	$con.Close();^
	"[Unlock-Packages().end]"%psl_dbg%^
}^
function RegCleanup-Package($pkg_fname_parts) {^
	"[RegCleanup-Package()]`nregistry scan"%psl_dbg%;^
	$pkg_name = $pkg_fname_parts[0] + '_';^
	$pkg_pid = '_' + $pkg_fname_parts[4];^
	$reg_pkg_keys = @();^
	foreach ($reg_sft_hive in $reg_sft_hives) {^
		foreach ($reg_sft_path in $reg_sft_paths_scn) {^
			$reg_pkg_keys += (reg query "$reg_sft_hive$reg_sft_path" /s /f $pkg_name /k).Where({$_.StartsWith('HKEY_') -and $_.Contains($pkg_pid)});^
		}^
	}^
	foreach ($reg_cls_hive in $reg_cls_hives) {^
		foreach ($reg_cls_path in $reg_cls_paths_scn) {^
			$reg_pkg_keys += (reg query "$reg_cls_hive$reg_cls_path" /s /f $pkg_name /k).Where({$_.StartsWith('HKEY_') -and $_.Contains($pkg_pid)});^
		}^
	}^
	$reg_pkg_keys += (reg query "$env:REG_APPX_STORE" /s /f $pkg_name /k).Where({$_.StartsWith('HKEY_') -and $_.Contains($pkg_pid)});^
	$reg_pkg_keys += (reg query "$env:REG32_APPX_STORE" /s /f $pkg_name /k).Where({$_.StartsWith('HKEY_') -and $_.Contains($pkg_pid)});^
	^
	"registry cleanup"%psl_dbg%;^
	foreach ($reg_pkg_key in $reg_pkg_keys) { $reg_pkg_key%psl_dbg%; reg delete $reg_pkg_key /f }^
	"[RegCleanup-Package().end]"%psl_dbg%;^
}^
main;^
;| powershell -noprofile - 

:_appx_unlock_and_delete.end
echo [appx_unlock_and_delete().end] %cll_dbg%
exit /b 0

:: --- メッセージ変数の内容を表示する (引数: 変数名)。記号を安全に表示するため、ここだけ遅延展開を有効にする ---
:say
setlocal enabledelayedexpansion
echo(!%~1!
endlocal
exit /b 0

:: --- 表示言語の決定とコードページの切り替え (引数: スクリプトの引数) ---
:: 仕様: README.md#表示言語日本語--english / 06_edge-remover/README.md#前提条件と制約 (-debug)
:init_lang
set "ORIG_CP="
for /f "tokens=2 delims=:." %%c in ('chcp') do set /a "ORIG_CP=%%c" >nul 2>&1
chcp 65001 >nul
set "UI_LANG="
set "ARG_DEBUG="
:init_lang.args
if "%~1"=="" goto init_lang.detect
if /i "%~1"=="-debug" set "ARG_DEBUG=1"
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
set "M_ARCH_UNSUPPORTED=x64 / x86 のみ対応です。このアーキテクチャには対応していません:"
set "M_NEED_ADMIN=右クリックして「管理者として実行」してください。"
set "M_HEADER=   Microsoft Edge 削除ツール"
set "M_MENU1=Edge を削除 (AppX 版も含む / WebView2 は残す)"
set "M_MENU1_NOTE=→ WebView2 に依存するアプリはそのまま動く"
set "M_MENU2=Edge と WebView2 を削除 (AppX 版も含む)"
set "M_MENU2_NOTE=→ Xbox / フォト / メール等の WebView2 依存アプリが動かなくなる"
set "M_MENU3=AppX 版 Edge のみ削除 (Chromium 版 Edge と WebView2 は残す)"
set "M_MENU3_NOTE=→ Chromium 版 Edge を消した後に残った AppX の掃除向け"
set "M_MENU4=終了"
set "M_WARN_IRREVERSIBLE=※ 削除は元に戻せません。先に Windows Update をすべて適用してください。"
set "M_PROMPT=番号を選択してください"
set "M_INVALID=無効な番号です。次の範囲で入力してください:"
set "M_MODE_EDGE=Edge (WebView2 は残す)"
set "M_MODE_BOTH=Edge と WebView2"
set "M_MODE_APPX=AppX 版 Edge"
set "M_CONFIRM_TARGET=削除対象:"
set "M_CONFIRM=削除は元に戻せません。実行しますか？"
set "M_DONE=削除が完了しました:"
set "M_DONE_NOTE=タスクバーのピン留めは、エクスプローラーの再起動後に消えます。"
set "M_ABORTED=削除を中止しました。何も削除していません。"
set "M_STEP_PREPARE=- 必要なファイルを準備中..."
set "M_PREPARE_FAIL=必要なファイルを取得できませんでした:"
set "M_ERR_NET=ネットワーク未接続"
set "M_ERR_DOWNLOAD=ダウンロード失敗"
set "M_ERR_HASH=SHA256 不一致"
set "M_STEP_UNINSTALL_EDGE=- Edge をアンインストール中..."
set "M_STEP_UNINSTALL_WV2=- WebView2 をアンインストール中..."
set "M_STEP_UNINSTALL_WV2_USER=- WebView2 (ユーザー単位) をアンインストール中..."
set "M_STEP_APPX=- AppX 版 Edge を削除中..."
set "M_STEP_CLEAN_EDGE=- Edge の残存ファイル・タスク・サービス・ショートカットを削除中..."
set "M_STEP_CLEAN_WV2=- WebView2 の残存フォルダを削除中..."
set "M_STEP_CLEAN_APPX=- AppX 版 Edge の残存フォルダを削除中..."
set "M_STEP_EXTRA=- Edge の追加データ (レジストリ / System32) を削除中..."
exit /b 0

:lang_en
set "M_ARCH_UNSUPPORTED=Only x64 and x86 are supported. Unsupported architecture:"
set "M_NEED_ADMIN=Right-click the file and choose Run as administrator."
set "M_HEADER=   Microsoft Edge Remover"
set "M_MENU1=Remove Edge (including the AppX package / keep WebView2)"
set "M_MENU1_NOTE=-> Apps that depend on WebView2 keep working"
set "M_MENU2=Remove Edge and WebView2 (including the AppX package)"
set "M_MENU2_NOTE=-> Apps that depend on WebView2, such as Xbox, Photos and Mail, stop working"
set "M_MENU3=Remove only the AppX package of Edge (keep Chromium Edge and WebView2)"
set "M_MENU3_NOTE=-> For cleaning up the AppX package left after Chromium Edge was removed"
set "M_MENU4=Exit"
set "M_WARN_IRREVERSIBLE=* Removal cannot be undone. Install all Windows updates first."
set "M_PROMPT=Select a number"
set "M_INVALID=Invalid number. Enter a number in this range:"
set "M_MODE_EDGE=Edge (keep WebView2)"
set "M_MODE_BOTH=Edge and WebView2"
set "M_MODE_APPX=AppX package of Edge"
set "M_CONFIRM_TARGET=To be removed:"
set "M_CONFIRM=Removal cannot be undone. Proceed?"
set "M_DONE=Removal completed:"
set "M_DONE_NOTE=Taskbar pins disappear after File Explorer restarts."
set "M_ABORTED=Removal was aborted. Nothing was removed."
set "M_STEP_PREPARE=- Preparing the required files..."
set "M_PREPARE_FAIL=Could not obtain the required files:"
set "M_ERR_NET=no network connection"
set "M_ERR_DOWNLOAD=download failed"
set "M_ERR_HASH=SHA256 mismatch"
set "M_STEP_UNINSTALL_EDGE=- Uninstalling Edge..."
set "M_STEP_UNINSTALL_WV2=- Uninstalling WebView2..."
set "M_STEP_UNINSTALL_WV2_USER=- Uninstalling WebView2 (per-user)..."
set "M_STEP_APPX=- Removing the AppX package of Edge..."
set "M_STEP_CLEAN_EDGE=- Removing leftover Edge files, tasks, services and shortcuts..."
set "M_STEP_CLEAN_WV2=- Removing leftover WebView2 folders..."
set "M_STEP_CLEAN_APPX=- Removing leftover AppX folders of Edge..."
set "M_STEP_EXTRA=- Removing extra Edge data (registry / System32)..."
exit /b 0
