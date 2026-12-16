#!/bin/bash -xv
#
# REBATE_MONTHRBT.FILEDATA.CGI >> リベート計算帳票ファイル出力
# Usage : REBATE_MONTHRBT.FILEDATA.CGI YYYYMM
#
# Written by WenChunYan/Date : 20210820

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/AP/REBATEMANAGE/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
shld=/home/trial/AP/REBATEMANAGE/CGI
dockershld=/home/creat/smart-cloud/gcloud-sdk            #dockerのシールディレクトリ

confd=/home/config
gcsd=$(selcol -c1 ${confd}/GCS_PATH)/SDHSUMSMT01

fileflg=$1
simemonth=$2

# エラー時の終了処理定義
ERROR_EXIT(){
    echo "ERROR"
    exit 1
}

shl=REBATE_MONTHRBT.FILEDATA.CGI
sudo -u creat ${dockershld}/cloudifshell.sh sdhsumsmt01 ${shld}/${shl} ${fileflg} ${simemonth}
[ $? -ne 0 ] && ERROR_EXIT


#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
