#!/bin/bash -xv
#
# NOPermission.CGI >>> 時間取得
# Usage : NOPermission.CGI
#
# Written by Jyo.Kaina(TRE・CHINA) /Date :11 Dec. 2019
# Alter by:shasha 20191111 

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/public_html/MISYUKIN/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
hour=$(date +%H)

# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

# ヘッダ出力
echo "Content-type:application/octet-stream;"
echo ""



cat /home/trial/public_html/MISYUKIN/CGI/NOPermission |
toh -l","                                             |
cat - <(echo $hour)                                   |
toh -l","                                             |
cat <(echo "[{\"posgres\":[") - <(echo "]}]")



#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0

