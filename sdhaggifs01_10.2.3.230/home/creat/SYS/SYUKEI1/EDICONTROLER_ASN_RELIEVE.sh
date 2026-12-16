#!/bin/bash -xv
#
# EDICONTROLER_ASN_RELIEVE.sh >> ASN実行制限
# Usage : EDICONTROLER_ASN_RELIEVE.sh <FILENAME>
#
# Written by lu.zejian /Date : 20170517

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
data_time=$(date +%Y%m%d)_$(date +%H%M%S)_$[$(date +%s%N)/1000000]
fileName=$1
countNum=$2
nameData=${HOME}/SYS/EDICONTROLER_ASN_JOBLIMIT.data
countData=${HOME}/SYS/EDICONTROLER_ASN_FILECOUNT.data
start=${HOME}/SYS/ASN/START${data_time}.TXT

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


sed -i "/${fileName}/d" ${nameData}
[ $? -eq 0 ] || ERROR_EXIT

echo ${fileName}>>${countData}

num=`wc -l ${countData} | awk '{print $1}'`

# 終了処理
rm -Rf ${tmp}-* &>/dev/null

if test -s ${nameData};then
  # ファイルの数が10より大きいか、または10に等しい、lomos転送実行
  # if [ ${num} ge ${countNum} ];then
  if [ ${num} -ge ${countNum} ];then
    >${start}
    >${countData}
    exit 0
  else
    exit 0
  fi
else
  >${start}
  >${countData}
  exit 0
fi

exit 0
