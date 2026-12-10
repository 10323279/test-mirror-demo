#!/bin/bash -xv
#
#
# Written by zhangqiang / Date : 20200304
HOME=/root
mkdir -p ${HOME}/LOG/
# 走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
#
#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////

gcloud auth activate-service-account --key-file /tmp/dwh-prd.json
gcloud config set project trc-dwh-prd-279805 
gcloud container clusters get-credentials smartserver-cluster-1  --zone=asia-northeast2-a

[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0
