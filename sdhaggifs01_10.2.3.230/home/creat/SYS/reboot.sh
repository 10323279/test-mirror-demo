#!/bin/bash -xv

HOME=/home/creat
logd=${HOME}/LOG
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

# 起動時刻の記録
echo "${HOSTNAME} $(basename $0) START $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 引き数の確認
[ $# -lt 1 ] && exit 1

svname=$1

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

#docker exec -i 7bb9e6280b93 /bin/bash -c 'cd /usr/local/cloud/ && ./reboot-pod.sh "'${svname}'"'
docker exec -i cloud-image /bin/bash -c 'cd /usr/local/cloud/ && ./reboot-pod.sh "'${svname}'"'
[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
rm -rf ${tmp}-* &>/dev/null
exit 0
