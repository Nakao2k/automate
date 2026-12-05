:: プロンプト
:: 現在のcustom_isoフォルダ構成にあわせて修正

@echo off
setlocal

set "RESULT=1"
set "SCRIPT_DIR=%~dp0"
set "CUSTOM_ISO_DIR=%SCRIPT_DIR%custom_iso"

:: 作成するカスタムWindows ISOを選択
echo Select the custom Windows ISO to create:
echo [1] Windows Server 2022 Eval
echo [2] Windows Server 2022 DataCenter Eval
echo [3] Windows Server 2022 Standard Eval
choice /C 123 /N /M "Select (1-3): "

if errorlevel 3 goto select_server2022_standard
if errorlevel 2 goto select_server2022_datacenter
if errorlevel 1 goto select_server2022
echo No valid selection was made.
goto finish

:select_server2022
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\WindowsServer_2022_eval_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_WindowsServer_2022_eval_jp.iso"
set "VOLUME_LABEL=Win2022_Eval"
goto build_iso

:select_server2022_datacenter
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\WindowsServer_2022_DataCenter_eval_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_WindowsServer_2022_DataCenter_eval_jp.iso"
set "VOLUME_LABEL=Win2022_DataCenter_Eval"
goto build_iso

:select_server2022_standard
set "SOURCE_DIR=%CUSTOM_ISO_DIR%\WindowsServer_2022_Standard_eval_jp"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_WindowsServer_2022_Standard_eval_jp.iso"
set "VOLUME_LABEL=Win2022_Standard_Eval"
goto build_iso

:build_iso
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
