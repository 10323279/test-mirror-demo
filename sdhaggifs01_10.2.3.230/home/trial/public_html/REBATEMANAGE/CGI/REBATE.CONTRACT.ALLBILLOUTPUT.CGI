#!/bin/bash -xv
#
# REBATE.CONTRACT.ALLBILLOUTPUT.CGI >> リベート契約書計算全部帳票ファイル出力キックオフ用
# Usage : REBATE.CONTRACT.ALLBILLOUTPUT.CGI YYYYMM
#
# Written by WenChunYan/Date : 20211125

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

# エラー時の終了処理定義
ERROR_EXIT(){
    echo "ERROR"
    exit 1
}

shl=REBATE.CONTRACT.ALLBILLOUTPUT.CGI

# 出力ファイル作成 9:月次処理：リベート伝票作成用 10:月次処理：商談報告書 11:月次処理：リベート明細　
if [ ${fileflg} == 9 ] || [ ${fileflg} == 10 ];then
    simemonth=$2  #指定計上月
    sudo -u creat ${dockershld}/cloudifshell.sh sdhsumsmt01 ${shld}/${shl} ${fileflg} ${simemonth} 
    [ $? -ne 0 ] && ERROR_EXIT
elif [ ${fileflg} == 11 ]; then
    contractnomoto=$2  #指定契約NO
    dateflg=$3     #月別出力OR日別出力
    bumonflg=$4    #単品別出力OR部門別出力
    simedateflg=$5  #締め日指定OR計上日指定
    simedate=$6
    sudo -u creat ${dockershld}/cloudifshell.sh sdhsumsmt01 ${shld}/${shl} ${fileflg} ${contractnomoto} ${dateflg} ${bumonflg} ${simedateflg} ${simedate}
    [ $? -ne 0 ] && ERROR_EXIT
fi



#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
