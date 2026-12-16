#!/bin/bash -xv
# 
# PROMOTION_DBOUTUPLOAD.CGI >>> PROMOTION UPLOAD 用DBOUT起動
# 
# Usage :  PROMOTION_DBOUTUPLOAD.CGI <lable> <Usercd>@<YYYYMMDDHHMMSS>
#
#/作成課題：50501001.(自動発注)ﾌﾟﾛﾓｰｼョﾝ再構築
#/作成時間：20200722
#/作成者　：jianghuifen
#/作成内容：ﾌﾟﾛﾓｰｼョﾝ大量データupload 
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

lable=$(readvalue -u "label" ${tmp}-data)
parameter=$(cat ${tmp}-data|readvalue -u "parameter" |sed 's/@/ /g')
shellname=DATAOUT_PGSQL.WEBUPLOAD.IF
list=LIST.PROMOTIONDBOUT_PG.WEBINSERT.IF
#モード毎に処理
${sys}/${shellname} ${list} ${lable} ${parameter}
if [ $? -eq 0 ];then
  echo "成功した"
else
  echo "失敗した"
  ERROR_TUCH
fi

# 終了処理
# /////////////////////////////////////////////////////////////////////////
# 終了
rm -fr ${tmp}-* 2>/dev/null
exit 0
