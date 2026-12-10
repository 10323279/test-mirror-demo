#!/bin/bash -xv
#
#
# Written by zhangqiang / Date : 20200907

HOME=/home/creat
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

# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
logd=${HOME}/LOG
sday=$(date +%Y%m%d)                         # 日付
yday=$(date -d '-1 days' +%Y%m%d)                         # 日付

rclone copy /RCV/STOCK/SKS/MST/${sday}/  gs://snd-trc-dwh-prd/SDHSUMSMT06/tmp/ --include "MST_PROD_DIFPRODUCTS*"
[ $? -ne 0 ] && ERROR_EXIT

rclone copy /RCV/STOCK/SKS/MST/${sday}/  gs://snd-trc-dwh-prd/SDHSUMSMT06/tmp/ --include "MST_PROD_DIFBUNRUI*"
[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録

# 終了
exit 0
