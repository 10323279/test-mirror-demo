#!/bin/bash -xv
#
# EDICONTROLER_ASN_JOBLIMITCLEAR.sh >> ASN制御ファイルクリア
# Usage : EDICONTROLER_ASN_JOBLIMITCLEAR.sh 
#
# Written by sha.sha /Date : 20200331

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
nameData=${HOME}/SYS/EDICONTROLER_ASN_JOBLIMIT.data


# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""



# エラー時の終了処理定義
ERROR_EXIT(){
  if [ $# -gt 0 ]; then
     echo "error: get file $1 failed"
  fi
  exit -1
}


# ファイルクリア
cat /dev/null > ${nameData}

[ $? -eq 0 ] || ERROR_EXIT

# 終了処理
rm -Rf ${tmp}-* &>/dev/null
exit 0
