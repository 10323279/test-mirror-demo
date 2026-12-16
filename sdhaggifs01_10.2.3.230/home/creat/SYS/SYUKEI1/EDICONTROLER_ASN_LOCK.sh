#!/bin/bash -xv
#
# EDICONTROLER_ASN_LOCK.sh >> ASN実行制限
# Usage : EDICONTROLER_ASN_LOCK.sh <KEY>
#
# Written by lu.zejian /Date : 20170814

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/creat
logd=${HOME}/LOG                     # ログディレクトリ
# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
sday=$(date +%Y%m%d)                             # 日付
key=$1
filename=$2
start=${HOME}/SYS/ASN/${filename}
lock=${HOME}/SYS/ASN/LOCK.TXT

# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""

# エラー時の終了処理定義
ERROR_EXIT(){
  if [ $# -gt 0 ]; then
     echo "error: get file $1 failed"
  fi
  exit 1
}

#UNLOCK
if [ $key == UNLOCK ];then
  if [ -e ${lock} ];then
    rm -f ${lock}
  fi
fi

# LOCK
if [ $key == LOCK ];then
  if [ -e ${start} ];then
    rm -f ${start}
  fi
  while [ -e ${lock} ];do
    sleep 1m
  done
  >${lock}
fi

exit 0
