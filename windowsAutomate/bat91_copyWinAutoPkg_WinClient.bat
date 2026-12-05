@echo off

:: Windows Imaging and Configuration Designer (WICD) のディレクトリパスを設定
set dir_wicd=%USERPROFILE%\Documents\Windows Imaging and Configuration Designer (WICD)

:: コピーするプロビジョニングパッケージ (ppkg) のファイル名を設定
set file_pkg=Win10_AutoInstall

@echo on

:: WICD ディレクトリから現在のディレクトリにプロビジョニングパッケージをコピー
copy "%dir_wicd%\%file_pkg%\%file_pkg%.ppkg" .

:: 処理が終了したことを確認するため、一時停止
pause
