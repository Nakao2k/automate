:: プロンプト
:: 現在のcustom_isoフォルダ構成にあわせて修正

@echo off
setlocal

set "RESULT=1"
set "SCRIPT_DIR=%~dp0"
set "CUSTOM_ISO_DIR=%SCRIPT_DIR%custom_iso"

for /f %%A in ('powershell.exe -NoProfile -Command "(Get-Date).AddYears(-1).Year.ToString().Substring(2) + [char]72 + [char]50"') do set "DEFAULT_RELEASE=%%A"
if not defined DEFAULT_RELEASE (
    echo ERROR: Could not determine the default release version.
    goto finish
)

set /p "RELEASE_VERSION=Enter release version (%DEFAULT_RELEASE%): "
if not defined RELEASE_VERSION set "RELEASE_VERSION=%DEFAULT_RELEASE%"
powershell.exe -NoProfile -Command "if ([string]::IsNullOrWhiteSpace($env:RELEASE_VERSION) -or $env:RELEASE_VERSION -notmatch '^[A-Za-z0-9_-]+$') { exit 1 }"
if errorlevel 1 (
    echo ERROR: Release version must contain only letters, numbers, underscores, or hyphens.
    goto finish
)

:: 作成するカスタムWindows ISOを選択
echo Select the custom Windows ISO to create:
echo [1] Windows 10
echo [2] Windows 10 Home
echo [3] Windows 10 Pro
echo [4] Windows 11
echo [5] Windows 11 Home
echo [6] Windows 11 Pro
echo [7] Windows 11 Pro No TPM
choice /C 1234567 /N /M "Select (1-7): "

if errorlevel 7 goto select_win11pro_notpm
if errorlevel 6 goto select_win11pro
if errorlevel 5 goto select_win11home
if errorlevel 4 goto select_win11
if errorlevel 3 goto select_win10pro
if errorlevel 2 goto select_win10home
if errorlevel 1 goto select_win10
echo No valid selection was made.
goto finish

:select_win10
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows10_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows10_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win10_%RELEASE_VERSION%"
goto build_iso

:select_win10home
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows10_Home_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows10_Home_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win10Home_%RELEASE_VERSION%"
goto build_iso

:select_win10pro
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows10_Pro_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows10_Pro_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win10Pro_%RELEASE_VERSION%"
goto build_iso

:select_win11
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows11_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows11_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win11_%RELEASE_VERSION%"
goto build_iso

:select_win11home
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows11_Home_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows11_Home_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win11Home_%RELEASE_VERSION%"
goto build_iso

:select_win11pro
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows11_Pro_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows11_Pro_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win11Pro_%RELEASE_VERSION%"
goto build_iso

:select_win11pro_notpm
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\Windows11_Pro_NoTPM_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_Windows11_Pro_NoTPM_%RELEASE_VERSION%_jp.iso"
set "VOLUME_LABEL=Win11ProNoTPM_%RELEASE_VERSION%"
goto build_iso

:build_iso
powershell.exe -NoProfile -Command "if ($env:VOLUME_LABEL.Length -gt 32) { exit 1 }"
if errorlevel 1 (
    echo ERROR: Volume label exceeds the 32-character limit.
    goto finish
)

:: Windows ADKのoscdimg.exeのパスを設定
set "OSCDIMG=%ProgramFiles(x86)%\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\%PROCESSOR_ARCHITECTURE%\Oscdimg\oscdimg.exe"

if not exist "%OSCDIMG%" (
    echo ERROR: oscdimg.exe was not found:
    echo "%OSCDIMG%"
    goto finish
)

:: ISOのブートセクター用ファイルを確認
if not exist "%SOURCE_DIR%\boot\etfsboot.com" (
    echo ERROR: Boot sector file was not found:
    echo "%SOURCE_DIR%\boot\etfsboot.com"
    goto finish
)

:: UEFIブート用ファイルを確認
if not exist "%SOURCE_DIR%\efi\microsoft\boot\efisys.bin" (
    echo ERROR: UEFI boot file was not found:
    echo "%SOURCE_DIR%\efi\microsoft\boot\efisys.bin"
    goto finish
)

:: oscdimg.exeを使ってISOイメージを作成
"%OSCDIMG%" -l%VOLUME_LABEL% -m -o -u2 -udfver102 "-bootdata:2#p0,e,b%SOURCE_DIR%\boot\etfsboot.com#pEF,e,b%SOURCE_DIR%\efi\microsoft\boot\efisys.bin" "%SOURCE_DIR%" "%OUTPUT_ISO%"
if errorlevel 1 (
    echo ISO creation failed.
    goto finish
)

echo ISO created: "%OUTPUT_ISO%"
set "RESULT=0"

:finish
:: 終了結果を確認できるよう一時停止
pause
exit /b %RESULT%
