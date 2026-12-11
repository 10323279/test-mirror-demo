#!/bin/bash -xv
#
#
# Written by zhangqiang / Date : 20200304

HOME=/root
# 走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
#
#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# 引き数の確認
[ $# -ne 3 ] && exit 1

gcsdir=$1
svname=$2
todir=$3
# パスの定義
export PATH=/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

#echo 'gcs=' ${gcsdir} # 打印
#gcloud auth activate-service-account --key-file /tmp/dwh-dev.json
#gcloud config set project trc-dwh-dev 
#gcloud container clusters get-credentials cluster-1  --zone=asia-northeast2-a

#[ $? -ne 0 ] && ERROR_EXIT

podname=`kubectl get --no-headers=true pods -o name  | awk -F "/" '{print $2}' | grep ${svname}`
kubectl  exec -it ${podname} -- bash -c "cd ${todir} && rclone move -v ${gcsdir} ./"
[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0
