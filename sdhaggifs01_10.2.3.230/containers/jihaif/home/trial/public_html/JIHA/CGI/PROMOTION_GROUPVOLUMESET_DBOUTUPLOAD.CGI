#!/bin/bash -xv
# 
# PROMOTION_GROUPVOLUMESET_DBOUTUPLOAD.CGI >>> GROUP別 PROMOTION UPLOAD 用DBOUT起動
# 
# Usage :  PROMOTION_GROUPVOLUMESET_DBOUTUPLOAD.CGI <lable> <Usercd>@<YYYYMMDDHHMMSS> <themcd> <固定列個数> <detailcd個数> <detail詳細str> <総計列数>
#
#/作成課題：50501001.(自動発注)ﾌﾟﾛﾓｰｼョﾝ再構築
#/作成時間：20200722
#/作成者　：jianghuifen
#/作成内容：ﾌﾟﾛﾓｰｼョﾝ大量データupload GROUP別 
#/修正時間：20201012
#/修正者　：jianghuifen
#/修正内容：幾つGROUP対応
#/755権限の変更
#/-----------------------------------------------------
# 
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:$PATH
export LANG=ja_JP.UTF-8

logd=/home/trial/AP/LOG
# 走行ログの記録
#echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
#exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
exec 2>/dev/null  #本番稼働時、是非ＬＯＧを記録しないで、上記の2行をコメントする

# 変数の定義
tmp=/tmp/$$-$(basename $0).$(date +%Y%m%d%H%M%S)
sys=/home/trial/SYS

# エラー時の終了処理定義
ERROR_TUCH(){
  exit 1
}

#SHELL実行なら必須
source /home/trial/.bashrc
export HOME=/home/trial
# /////////////////////////////////////////////////////////////////////////
# 処理部
# /////////////////////////////////////////////////////////////////////////
#ヘッダ出力
echo "Content-type:text/plain;charset=UTF-8"
echo ""

# 業務処理
echo ${QUERY_STRING}    | qsstr > ${tmp}-data

# パラメータ処理
lable=$(readvalue -u "label" ${tmp}-data)                             #ラベル名
parameter=$(cat ${tmp}-data|readvalue -u "parameter" |sed 's/@/ /g')  #Usercd@YYYYMMDDHHMMSS
themcd=$(readvalue -u "themcd" ${tmp}-data)                           #themcd
staticretu=$(readvalue -u "staticretu" ${tmp}-data)                   #固定列個数
detailcdnm=$(readvalue -u "detailcdnm" ${tmp}-data)                   #detailcd個数
detailcdstr=$(awk '$1=="detailcdstr"{print $2}' ${tmp}-data)          #groupcd detail詳細str
retunm=$(readvalue -u "retunm" ${tmp}-data)                           #file総計列数

#SHELL
shellnamedata=CHUPDATE_GROUPVOLUMESET.PROMOTION.UPLOAD
shellname=DATAOUT_PGSQL.WEBUPLOAD.IF
list=LIST.PROMOTIONDBOUT_PG.WEBINSERT.IF
#モード毎に処理
#データ加工
${sys}/${shellnamedata} ${lable} ${parameter} ${themcd} ${staticretu} ${detailcdnm} ${detailcdstr} ${retunm}
if [ $? -eq 0 ];then
  echo "データ加工成功した"
else
  echo "データ加工失敗した"
  ERROR_TUCH
fi

#DBOUT
#DETAILCDINFOR
lable=GROUPVOLUMESET_DETAILCDINFOR
${sys}/${shellname} ${list} ${lable} ${parameter}
if [ $? -eq 0 ];then
  echo "DETAILCDINFOR転送成功した"
else
  echo "DETAILCDINFOR転送失敗した"
  ERROR_TUCH
fi

#DETAILCD
lable=GROUPVOLUMESET_DETAILCD
${sys}/${shellname} ${list} ${lable} ${parameter}
if [ $? -eq 0 ];then
  echo "DETAILCD転送成功した"
else
  echo "DETAILCD転送失敗した"
  ERROR_TUCH
fi
# 終了処理
# /////////////////////////////////////////////////////////////////////////
# 終了
rm -fr ${tmp}-* 2>/dev/null
exit 0
