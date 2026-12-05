#!/bin/bash

# スクリプトのフォルダを基準にcustom_isoフォルダへ移動します
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG_DIR="${SCRIPT_DIR}/config"
CUSTOM_ISO_DIR="${SCRIPT_DIR}/custom_iso"
if [[ ! -d "${CUSTOM_ISO_DIR}" ]]; then
  echo "ERROR: custom_iso folder not found: ${CUSTOM_ISO_DIR}"
  exit 1
fi
cd "${CUSTOM_ISO_DIR}"

# isoファイルを解凍するディレクトリ
isofile=`ls -1 ubuntu*.iso | sed -e 's/\.iso$//'`

# isoバージョン
isover=`echo $isofile | grep -oP '\d{2}\.\d{2}' | head -n 1`

# 現在の時間 バックアップ用
bktime=`date +"%Y%m%d%H%M"`

# 解凍したディレクトリへ移動
cd ${isofile}

# [BOOT]フォルダを外に出す
mv '[BOOT]' ../BOOT

# 元のディレクトリに戻る
cd ..

# ディレクトリ作成
mkdir ${isofile}/_auto
mkdir ${isofile}/_auto/physical
mkdir ${isofile}/_auto/vm

# 空ファイルmeta-dataを作成
touch ${isofile}/_auto/physical/meta-data
touch ${isofile}/_auto/vm/meta-data

# user-dataを更新ファイルで上書き
cp "${CONFIG_DIR}/26.04_user-data-UEFI-physical.txt" ${isofile}/_auto/physical/user-data
cp "${CONFIG_DIR}/26.04_user-data-UEFI-vm.txt" ${isofile}/_auto/vm/user-data

# 元のgrub.confをバックアップ
mv ${isofile}/boot/grub/grub.cfg ${isofile}/boot/grub/grub.cfg_${bktime}

# grub.confを更新ファイルで上書き
cp "${CONFIG_DIR}/${isover}_grub.cfg" ${isofile}/boot/grub/grub.cfg

