@echo off
setlocal disabledelayedexpansion
title App Remover

:: 仕様: 07_app-remover/README.md
:: 表示言語: README.md#表示言語日本語--english (メッセージは末尾の :lang_ja / :lang_en)
:: 画面と削除の処理は、末尾の #PSBEGIN 以降の PowerShell で行う

:: 32bit cmd から起動された場合は 64bit cmd で再実行する (AppX の操作は 64bit で行う必要があるため)
if defined PROCESSOR_ARCHITEW6432 "%WinDir%\SysNative\cmd.exe" /c ""%~f0" %*" & exit /b

call :init_lang %*

:: 仕様: 07_app-remover/README.md#受入基準 (1: 管理者権限なしは終了)
openfiles >nul 2>&1
if %errorlevel% equ 0 goto run
call :say M_NEED_ADMIN
pause
goto quit

:run
set "APPRM_SELF=%~f0"
powershell -noprofile -c "$s=[IO.File]::ReadAllText($env:APPRM_SELF,[Text.Encoding]::UTF8); iex ($s -split '(?m)^#PSBEGIN\r?$')[1]"
if %errorlevel% equ 0 goto quit
call :say M_PS_FAILED
pause

:: --- 終了 (コードページを実行前に戻す) ---
:quit
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b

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
:: メッセージ (日本語 / English)。両方に同じ変数を定義する。! ^ " は使わない
:: ============================================================
:lang_ja
set "M_NEED_ADMIN=[ERROR] 右クリックして「管理者として実行」してください。"
set "M_PS_FAILED=[ERROR] PowerShell の処理が異常終了しました。"
set "M_HEADER=   プリインストールアプリ削除ツール"
set "M_MENU1=一覧から選んで削除する"
set "M_MENU2=おすすめをまとめて削除する"
set "M_MENU3=終了"
set "M_WARN=※ 復元メニューはありません。戻すときは Microsoft Store から入れ直してください。"
set "M_PROMPT=番号を選択してください (1-3)"
set "M_INVALID=[ERROR] 無効な番号です。1-3 を入力してください。"
set "M_SCANNING=アプリを確認しています..."
set "M_SCAN_FAILED=[ERROR] アプリの一覧を取得できませんでした:"
set "M_NONE=削除できる対象のアプリはありません。"
set "M_LEGEND=* はおすすめ"
set "M_SELECT=削除する番号 (例: 1,3 5-7 / 何も入力せず Enter で戻る)"
set "M_SELECT_INVALID=[ERROR] 入力が正しくありません。一覧の番号を指定してください。"
set "M_TARGETS=次のアプリを、全ユーザーと新しいユーザー向けの登録から削除します:"
set "M_CONFIRM=実行しますか？ (Y/N)"
set "M_REMOVING=削除中:"
set "M_OK=成功"
set "M_NG=失敗"
set "M_SUMMARY_OK=成功した件数:"
set "M_SUMMARY_NG=失敗した件数:"
set "M_BACK=Enter でメインメニューに戻ります"
set "M_APP_BingNews=ニュース"
set "M_APP_BingWeather=天気"
set "M_APP_BingSearch=Bing 検索"
set "M_APP_BingFinance=ファイナンス"
set "M_APP_BingSports=スポーツ"
set "M_APP_Solitaire=Solitaire Collection"
set "M_APP_Clipchamp=Clipchamp"
set "M_APP_Tips=ヒント"
set "M_APP_GetHelp=問い合わせ"
set "M_APP_Feedback=フィードバック Hub"
set "M_APP_Maps=マップ"
set "M_APP_People=People"
set "M_APP_Movies=映画 & テレビ"
set "M_APP_OfficeHub=Microsoft 365（Office のハブ）"
set "M_APP_OneNote=OneNote for Windows 10"
set "M_APP_Skype=Skype"
set "M_APP_ToDo=Microsoft To Do"
set "M_APP_PowerAutomate=Power Automate"
set "M_APP_Family=Microsoft Family"
set "M_APP_Teams=Teams"
set "M_APP_Outlook=Outlook（新しい版）"
set "M_APP_Mail=メールとカレンダー"
set "M_APP_Clock=クロック"
set "M_APP_StickyNotes=付箋"
set "M_APP_SoundRecorder=ボイス レコーダー"
set "M_APP_Copilot=Copilot"
set "M_APP_Cortana=Cortana"
set "M_APP_MixedReality=Mixed Reality ポータル"
set "M_APP_Viewer3D=3D ビューアー"
set "M_APP_Paint3D=ペイント 3D"
set "M_APP_Builder3D=3D Builder"
set "M_APP_Print3D=Print 3D"
set "M_APP_MobilePlans=モバイル通信プラン"
set "M_APP_Messaging=Microsoft メッセージング"
set "M_APP_Wallet=Microsoft Pay"
set "M_APP_DevHome=Dev Home"
set "M_APP_PhoneLink=スマートフォン連携"
set "M_APP_Xbox=Xbox（アプリとゲームバー）"
set "M_APP_Spotify=Spotify"
set "M_APP_TikTok=TikTok"
set "M_APP_LinkedIn=LinkedIn"
set "M_APP_Disney=Disney+"
set "M_APP_PrimeVideo=Prime Video"
set "M_APP_Netflix=Netflix"
set "M_APP_Facebook=Facebook / Instagram"
set "M_APP_WhatsApp=WhatsApp"
set "M_APP_King=Candy Crush などの King 製ゲーム"
exit /b 0

:lang_en
set "M_NEED_ADMIN=[ERROR] Right-click and choose Run as administrator."
set "M_PS_FAILED=[ERROR] The PowerShell process ended with an error."
set "M_HEADER=   Preinstalled App Remover"
set "M_MENU1=Choose apps from a list and remove them"
set "M_MENU2=Remove all recommended apps"
set "M_MENU3=Exit"
set "M_WARN=Note: there is no restore menu. Reinstall apps from Microsoft Store."
set "M_PROMPT=Select a number (1-3)"
set "M_INVALID=[ERROR] Invalid number. Enter 1-3."
set "M_SCANNING=Checking apps..."
set "M_SCAN_FAILED=[ERROR] Could not get the list of apps:"
set "M_NONE=There are no apps to remove."
set "M_LEGEND=* = recommended"
set "M_SELECT=Numbers to remove (e.g. 1,3 5-7 / press Enter to go back)"
set "M_SELECT_INVALID=[ERROR] Invalid input. Use numbers shown in the list."
set "M_TARGETS=These apps will be removed for all users and for new users:"
set "M_CONFIRM=Continue? (Y/N)"
set "M_REMOVING=Removing:"
set "M_OK=OK"
set "M_NG=FAILED"
set "M_SUMMARY_OK=Succeeded:"
set "M_SUMMARY_NG=Failed:"
set "M_BACK=Press Enter to return to the main menu"
set "M_APP_BingNews=News"
set "M_APP_BingWeather=Weather"
set "M_APP_BingSearch=Bing Search"
set "M_APP_BingFinance=Money"
set "M_APP_BingSports=Sports"
set "M_APP_Solitaire=Solitaire Collection"
set "M_APP_Clipchamp=Clipchamp"
set "M_APP_Tips=Tips"
set "M_APP_GetHelp=Get Help"
set "M_APP_Feedback=Feedback Hub"
set "M_APP_Maps=Maps"
set "M_APP_People=People"
set "M_APP_Movies=Movies & TV"
set "M_APP_OfficeHub=Microsoft 365 (Office hub)"
set "M_APP_OneNote=OneNote for Windows 10"
set "M_APP_Skype=Skype"
set "M_APP_ToDo=Microsoft To Do"
set "M_APP_PowerAutomate=Power Automate"
set "M_APP_Family=Microsoft Family"
set "M_APP_Teams=Teams"
set "M_APP_Outlook=Outlook (new)"
set "M_APP_Mail=Mail and Calendar"
set "M_APP_Clock=Clock"
set "M_APP_StickyNotes=Sticky Notes"
set "M_APP_SoundRecorder=Sound Recorder"
set "M_APP_Copilot=Copilot"
set "M_APP_Cortana=Cortana"
set "M_APP_MixedReality=Mixed Reality Portal"
set "M_APP_Viewer3D=3D Viewer"
set "M_APP_Paint3D=Paint 3D"
set "M_APP_Builder3D=3D Builder"
set "M_APP_Print3D=Print 3D"
set "M_APP_MobilePlans=Mobile Plans"
set "M_APP_Messaging=Microsoft Messaging"
set "M_APP_Wallet=Microsoft Pay"
set "M_APP_DevHome=Dev Home"
set "M_APP_PhoneLink=Phone Link"
set "M_APP_Xbox=Xbox (app and Game Bar)"
set "M_APP_Spotify=Spotify"
set "M_APP_TikTok=TikTok"
set "M_APP_LinkedIn=LinkedIn"
set "M_APP_Disney=Disney+"
set "M_APP_PrimeVideo=Prime Video"
set "M_APP_Netflix=Netflix"
set "M_APP_Facebook=Facebook / Instagram"
set "M_APP_WhatsApp=WhatsApp"
set "M_APP_King=Candy Crush and other King games"
exit /b 0

#PSBEGIN
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# 仕様: 07_app-remover/README.md#削除候補 (Id, おすすめ, パッケージ名のパターン)。表に無いものは扱わない
function App($id, $rec, [string[]]$patterns) { [pscustomobject]@{ Id = $id; Rec = $rec; Patterns = $patterns } }
$catalog = @(
    App 'BingNews'      $true  'Microsoft.BingNews'
    App 'BingWeather'   $true  'Microsoft.BingWeather'
    App 'BingSearch'    $true  'Microsoft.BingSearch'
    App 'BingFinance'   $true  'Microsoft.BingFinance'
    App 'BingSports'    $true  'Microsoft.BingSports'
    App 'Solitaire'     $true  'Microsoft.MicrosoftSolitaireCollection'
    App 'Clipchamp'     $true  'Clipchamp.Clipchamp'
    App 'Tips'          $true  'Microsoft.Getstarted'
    App 'GetHelp'       $false 'Microsoft.GetHelp'
    App 'Feedback'      $true  'Microsoft.WindowsFeedbackHub'
    App 'Maps'          $true  'Microsoft.WindowsMaps'
    App 'People'        $true  'Microsoft.People'
    App 'Movies'        $false 'Microsoft.ZuneVideo'
    App 'OfficeHub'     $true  'Microsoft.MicrosoftOfficeHub'
    App 'OneNote'       $false 'Microsoft.Office.OneNote'
    App 'Skype'         $true  'Microsoft.SkypeApp'
    App 'ToDo'          $false 'Microsoft.Todos'
    App 'PowerAutomate' $true  'Microsoft.PowerAutomateDesktop'
    App 'Family'        $true  'MicrosoftCorporationII.MicrosoftFamily'
    App 'Teams'         $false 'MSTeams', 'MicrosoftTeams'
    App 'Outlook'       $false 'Microsoft.OutlookForWindows'
    App 'Mail'          $false 'microsoft.windowscommunicationsapps'
    App 'Clock'         $false 'Microsoft.WindowsAlarms'
    App 'StickyNotes'   $false 'Microsoft.MicrosoftStickyNotes'
    App 'SoundRecorder' $false 'Microsoft.WindowsSoundRecorder'
    App 'Copilot'       $true  'Microsoft.Copilot', 'Microsoft.Windows.Ai.Copilot.Provider'
    App 'Cortana'       $true  'Microsoft.549981C3F5F10'
    App 'MixedReality'  $true  'Microsoft.MixedReality.Portal'
    App 'Viewer3D'      $true  'Microsoft.Microsoft3DViewer'
    App 'Paint3D'       $true  'Microsoft.MSPaint'
    App 'Builder3D'     $true  'Microsoft.3DBuilder'
    App 'Print3D'       $true  'Microsoft.Print3D'
    App 'MobilePlans'   $true  'Microsoft.OneConnect'
    App 'Messaging'     $true  'Microsoft.Messaging'
    App 'Wallet'        $true  'Microsoft.Wallet'
    App 'DevHome'       $true  'Microsoft.Windows.DevHome'
    App 'PhoneLink'     $false 'Microsoft.YourPhone'
    App 'Xbox'          $false 'Microsoft.GamingApp', 'Microsoft.XboxApp', 'Microsoft.XboxGamingOverlay', 'Microsoft.XboxGameOverlay', 'Microsoft.XboxSpeechToTextOverlay', 'Microsoft.Xbox.TCUI'
    App 'Spotify'       $false '*.SpotifyMusic'
    App 'TikTok'        $false '*.TikTok'
    App 'LinkedIn'      $false '*.LinkedInforWindows'
    App 'Disney'        $false 'Disney.37853FC22B2CE'
    App 'PrimeVideo'    $false 'AmazonVideo.PrimeVideo'
    App 'Netflix'       $false '*.Netflix'
    App 'Facebook'      $false 'Facebook.*'
    App 'WhatsApp'      $false '*.WhatsAppDesktop'
    App 'King'          $true  'king.com.*'
)

function Get-AppName($app) { [Environment]::GetEnvironmentVariable('M_APP_' + $app.Id) }

function Test-Match($name, $patterns) {
    foreach ($p in $patterns) { if ($name -like $p) { return $true } }
    return $false
}

function Get-Installed($app, $type) {
    @(Get-AppxPackage -AllUsers -PackageTypeFilter $type | Where-Object { Test-Match $_.Name $app.Patterns })
}

function Get-Provisioned($app) {
    @(Get-AppxProvisionedPackage -Online | Where-Object { Test-Match $_.DisplayName $app.Patterns })
}

# いずれかのユーザーにインストールされているか、新しいユーザー向けに登録されているアプリを返す
function Get-PresentApps {
    Write-Host $env:M_SCANNING
    $names = @(Get-AppxPackage -AllUsers | ForEach-Object { $_.Name }) +
             @(Get-AppxProvisionedPackage -Online | ForEach-Object { $_.DisplayName })
    foreach ($app in $catalog) {
        foreach ($n in $names) {
            if (Test-Match $n $app.Patterns) { $app; break }
        }
    }
}

# 仕様: 07_app-remover/README.md#削除の範囲 / #受入基準 (7, 9)
# 削除後にもう一度確認し、何も残っていなければ成功とする
function Remove-App($app) {
    $errors = @()
    foreach ($pkg in (Get-Provisioned $app)) {
        try { Remove-AppxProvisionedPackage -Online -PackageName $pkg.PackageName | Out-Null }
        catch { $errors += $_.Exception.Message }
    }
    # バンドルを先に削除し、残った単体パッケージを削除する
    foreach ($type in 'Bundle', 'Main') {
        foreach ($pkg in (Get-Installed $app $type)) {
            try { Remove-AppxPackage -AllUsers -Package $pkg.PackageFullName }
            catch { $errors += $_.Exception.Message }
        }
    }
    $left = @(Get-Installed $app 'Main').Count + @(Get-Provisioned $app).Count
    [pscustomobject]@{ Ok = ($left -eq 0); Errors = $errors }
}

# "1,3 5-7" を番号の配列にする。1 つでも不正なら $null
function ConvertTo-Numbers($text, $max) {
    $result = @()
    foreach ($token in ($text -split '[,\s]+' | Where-Object { $_ })) {
        if ($token -notmatch '^([0-9]{1,4})(-([0-9]{1,4}))?$') { return $null }
        $from = [int]$Matches[1]
        $to = if ($Matches[3]) { [int]$Matches[3] } else { $from }
        if ($from -lt 1 -or $to -gt $max -or $from -gt $to) { return $null }
        $result += $from..$to
    }
    if ($result.Count -eq 0) { return $null }
    $result | Sort-Object -Unique
}

# 仕様: 07_app-remover/README.md#一覧から選んで削除する1
function Select-Apps($apps) {
    Write-Host ''
    for ($i = 0; $i -lt $apps.Count; $i++) {
        $mark = if ($apps[$i].Rec) { '*' } else { ' ' }
        Write-Host ('{0,3}. {1} {2}' -f ($i + 1), $mark, (Get-AppName $apps[$i]))
    }
    Write-Host ''
    Write-Host $env:M_LEGEND
    while ($true) {
        $text = Read-Host $env:M_SELECT
        if (-not "$text".Trim()) { return }
        $numbers = ConvertTo-Numbers $text $apps.Count
        if ($null -ne $numbers) { return $numbers | ForEach-Object { $apps[$_ - 1] } }
        Write-Host $env:M_SELECT_INVALID
    }
}

# 削除を実行したら $true
function Invoke-Removal($apps) {
    Write-Host ''
    Write-Host $env:M_TARGETS
    foreach ($app in $apps) { Write-Host ('  - ' + (Get-AppName $app)) }
    Write-Host ''
    if ((Read-Host $env:M_CONFIRM) -ne 'Y') { return $false }

    $ok = 0
    $ng = 0
    foreach ($app in $apps) {
        Write-Host ('{0} {1}' -f $env:M_REMOVING, (Get-AppName $app))
        try { $result = Remove-App $app }
        catch { $result = [pscustomobject]@{ Ok = $false; Errors = @($_.Exception.Message) } }
        if ($result.Ok) {
            $ok++
            Write-Host ('  [' + $env:M_OK + ']') -ForegroundColor Green
        } else {
            $ng++
            Write-Host ('  [' + $env:M_NG + ']') -ForegroundColor Red
            foreach ($e in $result.Errors) { Write-Host ('  ' + $e) }
        }
    }
    Write-Host ''
    Write-Host ('{0} {1}' -f $env:M_SUMMARY_OK, $ok)
    Write-Host ('{0} {1}' -f $env:M_SUMMARY_NG, $ng)
    return $true
}

# 仕様: 07_app-remover/README.md#使用方法
while ($true) {
    Clear-Host
    Write-Host '==========================================='
    Write-Host $env:M_HEADER
    Write-Host '==========================================='
    Write-Host (' [1] ' + $env:M_MENU1)
    Write-Host (' [2] ' + $env:M_MENU2)
    Write-Host (' [3] ' + $env:M_MENU3)
    Write-Host '-------------------------------------------'
    Write-Host $env:M_WARN
    Write-Host '-------------------------------------------'
    $choice = Read-Host $env:M_PROMPT
    if ($choice -eq '3') { break }
    if ($choice -ne '1' -and $choice -ne '2') {
        Write-Host $env:M_INVALID
        Start-Sleep 2
        continue
    }

    try { $present = @(Get-PresentApps) }
    catch {
        Write-Host ($env:M_SCAN_FAILED + ' ' + $_.Exception.Message)
        $null = Read-Host $env:M_BACK
        continue
    }
    $candidates = @(if ($choice -eq '2') { $present | Where-Object { $_.Rec } } else { $present })
    if ($candidates.Count -eq 0) {
        Write-Host $env:M_NONE
        $null = Read-Host $env:M_BACK
        continue
    }

    $targets = @(if ($choice -eq '1') { Select-Apps $candidates } else { $candidates })
    if ($targets.Count -eq 0) { continue }
    if (Invoke-Removal $targets) { $null = Read-Host $env:M_BACK }
}
exit 0
