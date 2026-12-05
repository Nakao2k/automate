@echo off

echo Select the autounattend XML file:
echo [A] Windows Server 2022 Eval RDP
echo [B] Windows Server 2022 Eval RDP and WinRM
echo [C] Windows Server 2022 DataCenter Eval RDP
echo [D] Windows Server 2022 DataCenter Eval RDP and WinRM
echo [E] Windows Server 2022 Standard Eval RDP
echo [F] Windows Server 2022 Standard Eval RDP and WinRM
choice /C ABCDEF /N /M "Select (A-F): "

if errorlevel 6 goto copy_server2022_standard_winrm
if errorlevel 5 goto copy_server2022_standard_rdp
if errorlevel 4 goto copy_server2022_datacenter_winrm
if errorlevel 3 goto copy_server2022_datacenter_rdp
if errorlevel 2 goto copy_server2022_eval_winrm
goto copy_server2022_eval_rdp

:copy_server2022_eval_rdp
set "dest_dir=custom_iso\WindowsServer_2022_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_eval_jp_Rdp.xml"
goto copy_file

:copy_server2022_eval_winrm
set "dest_dir=custom_iso\WindowsServer_2022_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_eval_jp_RdpWinrm.xml"
goto copy_file

:copy_server2022_datacenter_rdp
set "dest_dir=custom_iso\WindowsServer_2022_DataCenter_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_DataCenter_eval_jp_Rdp.xml"
goto copy_file

:copy_server2022_datacenter_winrm
set "dest_dir=custom_iso\WindowsServer_2022_DataCenter_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_DataCenter_eval_jp_RdpWinrm.xml"
goto copy_file

:copy_server2022_standard_rdp
set "dest_dir=custom_iso\WindowsServer_2022_Standard_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_Standard_eval_jp_Rdp.xml"
goto copy_file

:copy_server2022_standard_winrm
set "dest_dir=custom_iso\WindowsServer_2022_Standard_eval_jp"
set "src_file=autounattend\autounattend_WindowsServer_2022_Standard_eval_jp_RdpWinrm.xml"
goto copy_file

:copy_file
copy "%src_file%" "%dest_dir%\autounattend.xml"
if errorlevel 1 (
    echo Copy failed.
) else (
    echo Copy completed.
)

pause
