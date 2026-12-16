#!/bin/bash -xv
#
#
# Written by zhangqiang / Date : 20200304
HOME=/root
mkdir -p ${HOME}/LOG/
mkdir -p ${HOME}/UNIQ/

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

# 引き数の確認
[ $# -ne 2 ] && exit 1

svname=$1
shell=$2
count=10

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

#gcloud auth activate-service-account --key-file dwh-dev.json
#gcloud config set project trc-dwh-dev 
#gcloud container clusters get-credentials cluster-1  --zone=asia-northeast2-a

# 循環の回数はファイル(count)に設定する
    for ((datacount=1;datacount<=${count};datacount++)) ; do
      podname=`kubectl get --no-headers=true pods -o name  | awk -F "/" '{print $2}' | grep ${svname}`
        if [ $? -eq 0 ];then
          # 取得成功
          break
        else
          # 取得失敗
          if [ ${datacount} -eq ${count} ] ; then
            #取得が全部失敗した
            ERROR_EXIT "pod取得失敗"
            break
          else
            #リカバリー
            echo "${svname} 第 ${datacount} 回リカバリー"
            sleep 60s
          fi
        fi
    : ; done
#podname=`kubectl get --no-headers=true pods -o name  | awk -F "/" '{print $2}' | grep ${svname}`
#kubectl  exec -it syukei-sdhsumsmt04-pod-0 -- /tmp/test
[ $? -ne 0 ] && ERROR_EXIT

kubectl  exec -it ${podname} -- ${shell} 
[ $? -ne 0 ] && ERROR_EXIT

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0
