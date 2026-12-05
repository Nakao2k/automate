@echo off

echo Select the autounattend XML file:
echo [A] Windows 10
echo [B] Windows 10 Home
echo [C] Windows 10 Pro
echo [D] Windows 11
echo [E] Windows 11 Home
echo [F] Windows 11 Pro
echo [G] Windows 11 Pro No TPM
choice /C ABCDEFG /N /M "Select (A-G): "

if errorlevel 7 goto copy_win11pro_notpm
if errorlevel 6 goto copy_win11pro
if errorlevel 5 goto copy_win11home
if errorlevel 4 goto copy_win11
if errorlevel 3 goto copy_win10pro
if errorlevel 2 goto copy_win10home
goto copy_win10

:copy_win10
set "dest_dir=custom_iso\Windows10_jp"
set "src_file=autounattend\autounattend_Windows10_jp.xml"
goto copy_file

:copy_win10home
set "dest_dir=custom_iso\Windows10_Home_jp"
set "src_file=autounattend\autounattend_Windows10_Home_jp.xml"
goto copy_file

:copy_win10pro
set "dest_dir=custom_iso\Windows10_Pro_jp"
set "src_file=autounattend\autounattend_Windows10_Pro_jp.xml"
goto copy_file

:copy_win11
set "dest_dir=custom_iso\Windows11_jp"
set "src_file=autounattend\autounattend_Windows11_jp.xml"
goto copy_file

:copy_win11home
set "dest_dir=custom_iso\Windows11_Home_jp"
set "src_file=autounattend\autounattend_Windows11_Home_jp.xml"
goto copy_file

:copy_win11pro
set "dest_dir=custom_iso\Windows11_Pro_jp"
set "src_file=autounattend\autounattend_Windows11_Pro_jp.xml"
goto copy_file

:copy_win11pro_notpm
set "dest_dir=custom_iso\Windows11_Pro_NoTPM_jp"
set "src_file=autounattend\autounattend_Windows11_Pro_jp_NoTPM.xml"
goto copy_file

:copy_file

if not exist "%dest_dir%\" (
    mkdir "%dest_dir%"
    if errorlevel 1 (
        echo Failed to create destination directory: "%dest_dir%"
        goto finish
    )
)

copy "%src_file%" "%dest_dir%\autounattend.xml"
if errorlevel 1 (
    echo Autounattend XML copy failed.
) else (
    copy "%~dp0Win10_AutoInstall.ppkg" "%dest_dir%\Win10_AutoInstall.ppkg"
    if errorlevel 1 (
        echo Provisioning package copy failed.
    ) else (
        echo Autounattend XML and provisioning package copy completed.
    )
)

:finish
pause

