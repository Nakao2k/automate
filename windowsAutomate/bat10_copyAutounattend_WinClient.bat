@echo off
setlocal EnableDelayedExpansion

set "xml_dir=autounattend"
set "dest_root=custom_iso"
set /a count=0
for %%F in ("%xml_dir%\autounattend_*.xml") do (
    if exist "%%~fF" (
        set /a count+=1
        set "xml[!count!]=%%~nxF"
        echo [!count!] %%~nxF
    )
)

if !count! EQU 0 (
    echo No XML files found in "%xml_dir%".
    goto finish
)

:select_xml
set "selection="
set /p "selection=Select an XML file by number: "
if not defined selection goto finish
set "src_file="
for /l %%I in (1,1,!count!) do (
    if "!selection!"=="%%I" set "src_file=!xml[%%I]!"
)
if not defined src_file (
    echo ERROR: Invalid XML file selection.
    goto finish
)

echo.
echo Select the destination folder:
set /a count=0
for /d %%D in ("%dest_root%\*") do (
    if exist "%%~fD\" (
        set /a count+=1
        set "folder[!count!]=%%~nxD"
        echo [!count!] %%~nxD
    )
)

if !count! EQU 0 (
    echo No folders found in "%dest_root%".
    goto finish
)

:select_dest
set "selection="
set /p "selection=Select a destination folder by number: "
if not defined selection goto finish
set "dest_name="
for /l %%I in (1,1,!count!) do (
    if "!selection!"=="%%I" set "dest_name=!folder[%%I]!"
)
if not defined dest_name (
    echo Invalid selection.
    goto select_dest
)
set "dest_dir=%dest_root%\!dest_name!"
for %%F in ("!src_file!") do set "label_name=%%~nF"
set "label_name=!label_name:autounattend_=!"
set "copy_ppkg="
for %%F in ("%xml_dir%\autounattend_Windows1*.xml") do (
    if /i "%%~nxF"=="!src_file!" set "copy_ppkg=1"
)

copy "%xml_dir%\!src_file!" "!dest_dir!\autounattend.xml"
if errorlevel 1 (
    echo Autounattend XML copy failed.
    goto finish
)
if defined copy_ppkg (
    copy "%~dp0Win10_AutoInstall.ppkg" "!dest_dir!\Win10_AutoInstall.ppkg"
    if errorlevel 1 (
        echo Provisioning package copy failed.
        goto finish
    )
)

type nul > "!dest_dir!\LABEL-!label_name!.txt"
if errorlevel 1 (
    echo Label text file creation failed.
) else if defined copy_ppkg (
    echo Autounattend XML, provisioning package, and label file copy completed.
) else (
    echo Autounattend XML and label file copy completed.
)

:finish
pause

