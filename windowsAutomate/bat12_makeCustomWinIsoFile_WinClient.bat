@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "RESULT=1"
set "SCRIPT_DIR=%~dp0"
set "CUSTOM_ISO_DIR=%SCRIPT_DIR%custom_iso"
set "VOLUME_LABEL="
set "VOLUME_LABEL_ARG="

echo Select a source folder:
set /a FOLDER_COUNT=0
for /d %%D in ("%CUSTOM_ISO_DIR%\*") do (
    if exist "%%~fD\" (
        set /a FOLDER_COUNT+=1
        set "SOURCE_FOLDER[!FOLDER_COUNT!]=%%~nxD"
        echo [!FOLDER_COUNT!] %%~nxD
    )
)

if !FOLDER_COUNT! EQU 0 (
    echo ERROR: No source folders found in "%CUSTOM_ISO_DIR%".
    goto finish
)

:select_source_folder
set "FOLDER_SELECTION="
set /p "FOLDER_SELECTION=Select a folder number: "
if not defined FOLDER_SELECTION goto finish
set "SOURCE_NAME="
for /l %%I in (1,1,!FOLDER_COUNT!) do (
    if "!FOLDER_SELECTION!"=="%%I" set "SOURCE_NAME=!SOURCE_FOLDER[%%I]!"
)
if not defined SOURCE_NAME (
    echo Invalid selection.
    goto select_source_folder
)

set "SOURCE_DIR=%CUSTOM_ISO_DIR%\!SOURCE_NAME!"
set "OUTPUT_ISO=%CUSTOM_ISO_DIR%\OS_CUSTOM_!SOURCE_NAME!.iso"
goto build_iso

:build_iso
for %%F in ("%SOURCE_DIR%\LABEL-*.txt") do (
    if exist "%%~fF" if not defined VOLUME_LABEL set "VOLUME_LABEL=%%~nF"
)
if defined VOLUME_LABEL set "VOLUME_LABEL=!VOLUME_LABEL:~6,32!"
if defined VOLUME_LABEL set "VOLUME_LABEL_ARG=-l!VOLUME_LABEL!"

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
"%OSCDIMG%" %VOLUME_LABEL_ARG% -m -o -u2 -udfver102 "-bootdata:2#p0,e,b%SOURCE_DIR%\boot\etfsboot.com#pEF,e,b%SOURCE_DIR%\efi\microsoft\boot\efisys.bin" "%SOURCE_DIR%" "%OUTPUT_ISO%"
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
