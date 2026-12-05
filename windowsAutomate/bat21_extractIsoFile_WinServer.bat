@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "RESULT=1"
set "CUSTOM_ISO_DIR=%~dp0custom_iso"
set "ISO_PATH="

set /p "ISO_PATH=Enter ISO file name (in custom_iso) or full path: "
if not defined ISO_PATH (
    echo ERROR: No ISO file was specified.
    goto finish
)

if not exist "%ISO_PATH%" if exist "%CUSTOM_ISO_DIR%\%ISO_PATH%" set "ISO_PATH=%CUSTOM_ISO_DIR%\%ISO_PATH%"
if not exist "%ISO_PATH%" (
    echo ERROR: ISO file not found: "%ISO_PATH%"
    goto finish
)

for %%I in ("%ISO_PATH%") do if /i not "%%~xI"==".iso" (
    echo ERROR: The selected file is not an ISO file.
    goto finish
)

set "SEVENZIP="
for %%P in ("%ProgramFiles%\7-Zip\7z.exe" "%ProgramFiles(x86)%\7-Zip\7z.exe") do (
    if not defined SEVENZIP if exist "%%~P" set "SEVENZIP=%%~P"
)
if not defined SEVENZIP (
    for /f "delims=" %%P in ('where.exe 7z.exe 2^>nul') do if not defined SEVENZIP set "SEVENZIP=%%P"
)
if not defined SEVENZIP (
    echo ERROR: 7-Zip was not found. Install 7-Zip or add 7z.exe to PATH.
    goto finish
)

echo Select a destination folder:
set /a DEST_COUNT=0
for /f "delims=" %%D in ('dir /b /ad /on "%CUSTOM_ISO_DIR%" 2^>nul') do (
    set /a DEST_COUNT+=1
    echo [!DEST_COUNT!] %%D
    set "DEST_FOLDER[!DEST_COUNT!]=%CUSTOM_ISO_DIR%\%%D"
)

if !DEST_COUNT! EQU 0 (
    echo ERROR: No destination folders found in "%CUSTOM_ISO_DIR%".
    goto finish
)

set "DEST_SELECTION="
set /p "DEST_SELECTION=Select a destination folder number: "
echo(!DEST_SELECTION!| findstr.exe /r /x "[1-9][0-9]*" >nul
if errorlevel 1 (
    echo ERROR: Enter a valid folder number.
    goto finish
)
if not "!DEST_SELECTION:~2,1!"=="" (
    echo ERROR: Folder numbers must be between 1 and 99.
    goto finish
)
if !DEST_SELECTION! GTR !DEST_COUNT! (
    echo ERROR: Select a number from 1 to !DEST_COUNT!.
    goto finish
)
set "DEST_DIR=!DEST_FOLDER[%DEST_SELECTION%]!"
set "DEST_NOT_EMPTY="
for /f "delims=" %%A in ('dir /b /a "%DEST_DIR%" 2^>nul') do set "DEST_NOT_EMPTY=1"

if defined DEST_NOT_EMPTY (
    echo WARNING: The destination is not empty. Files with matching names may be overwritten.
    choice /C YN /N /M "Continue? (Y/N): "
    if errorlevel 2 (
        echo Extraction canceled.
        set "RESULT=0"
        goto finish
    )
)

echo Extracting "%ISO_PATH%" to "%DEST_DIR%"...
"%SEVENZIP%" x -y "-o%DEST_DIR%" "%ISO_PATH%"
set "RESULT=%ERRORLEVEL%"

if %RESULT% GEQ 2 (
    echo ERROR: 7-Zip extraction failed with exit code %RESULT%.
    goto finish
)
if %RESULT% EQU 1 (
    echo Extraction completed with warnings.
    goto finish
)

echo Extraction completed successfully.

:finish
pause
exit /b %RESULT%