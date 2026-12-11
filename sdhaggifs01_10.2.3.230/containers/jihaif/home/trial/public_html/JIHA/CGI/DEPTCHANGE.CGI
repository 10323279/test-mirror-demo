#!/bin/bash -xv
# 
# DEPTCHANGE.CGI >>> 部門変更自動化_ゾーン関連TBLの洗替
# 
# Usage :  DEPTCHANGE.CGI
# 
#/作成課題：400008_部門変更自動化(機能追加)
#/作成時間：20191031
#/作成者　：10121841xiexiaodan
#/作成内容：部門変更自動化_ゾーン関連TBLの洗替
#/-----------------------------------------------------
# 
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:$PATH
export LANG=ja_JP.UTF-8

logd=/home/trial/AP/LOG
# 走行ログの記録
echo   "${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
#exec 2>/dev/null  #本番稼働時、是非ＬＯＧを記録しないで、上記の2行をコメントする

# 変数の定義
tmp=/tmp/$$-$(basename $0).$(date +%Y%m%d%H%M%S)
sys=/home/trial/SYS

# エラー時の終了処理定義
ERROR_TUCH(){
  exit 1
}

source /home/trial/.bashrc
export HOME=/home/trial
# /////////////////////////////////////////////////////////////////////////
# 処理部
# /////////////////////////////////////////////////////////////////////////
#ヘッダ出力
echo "Content-type:text/plain;charset=UTF-8"
echo

# 業務処理
echo ${QUERY_STRING}    | qsstr > ${tmp}-data
# パラメータ処理

shellname=$(readvalue -u "shellname" ${tmp}-data)
parameter=$(cat ${tmp}-data|readvalue -u "parameter" |sed 's/@/ /g')

#モード毎に処理
${sys}/${shellname} ${parameter}

# 終了処理
# /////////////////////////////////////////////////////////////////////////
#終了時刻の記録
#echo "${HOSTNAME} $(basename $0) END   $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
rm -fr ${tmp}-* 2>/dev/null
exit 0
