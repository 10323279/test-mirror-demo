#!/bin/bash -xv
#
# UPDATE_STANDARD_PRICE.CGI >>>緊急売価変更
# Usage : UPDATE_STANDARD_PRICE.CGI
#
# Author :gao.changshui Date :20220513

# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial/AP/FCKIKAN

#走行ログの記録
echo "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)


ERROR_EXIT(){
  echo '1'
  exit 1
}

# ヘッダ出力
echo "Content-type:application/octet-stream;"
echo ""

# パラメータを獲得
dd bs=$CONTENT_LENGTH |qsstr > ${tmp}-param
bodyList=$(readvalue -udataList $tmp-param)

branchCd=$(readvalue -ubranchCd $tmp-param |fmtfixed -w4 -c1)

echo "0"
#/////////////////////////////////////////////////////////////
#処理終了
#////////////////////////////////////////////////////////////
#一時ファイルを削除
rm -rf ${tmp}-* &>/dev/null
exit 0
