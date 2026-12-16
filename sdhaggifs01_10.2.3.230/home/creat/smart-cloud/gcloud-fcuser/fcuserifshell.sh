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

dataname=$1

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

if [ `docker ps|grep fcuser |wc -l` -lt 1 ] 
  then
      docker run -itd --name="fcuser" -v /RCV/FCUSER:/RCV/FCUSER fcuser bash 
fi
[ $? -ne 0 ] && ERROR_EXIT

docker exec -i fcuser /bin/bash -c 'cd /usr/local/fcuser/ && ./getpoddata.sh "'${dataname}'"'
[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0
