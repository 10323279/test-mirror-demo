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
[ $# -ne 1 ] && exit 1

dataname=$1
rcvd=/RCV/FCUSER

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

#対象データ作成
if [ "${dataname}" == "datatoaut" ] ; then
  kubectl exec -it tc-fc-report-0 -n ns-tcmd -- /home/trial/SYS/FCUSER/DISTRI_FCUSER.DAY.TOAUTH
  [ $? -eq 0 ] || ERROR_EXIT "対象データ作成は失敗した"
fi

if [ "${dataname}" == "datatomd" ] ; then
  kubectl exec -it tc-fc-report-0 -n ns-tcmd -- /home/trial/SYS/FCUSER/DISTRI_FCUSER.DAY.TOMD
  [ $? -eq 0 ] || ERROR_EXIT "対象データ作成は失敗した"
fi

if [ "${dataname}" == "datatomdstaff" ] ; then
  kubectl exec -it tc-fc-report-0 -n ns-tcmd -- /home/trial/SYS/FCUSER/DISTRI_FCUSER.DAY.TOMD_STAFF
  [ $? -eq 0 ] || ERROR_EXIT "対象データ作成は失敗した"
fi

if [ "${dataname}" == "datatopacer" ] ; then
  kubectl exec -it tc-fc-report-0 -n ns-tcmd -- /home/trial/SYS/FCUSER/DISTRI_FCUSER.DAY.TOPACER
  [ $? -eq 0 ] || ERROR_EXIT "対象データ作成は失敗した"
fi

#対象データダウンロード
kubectl cp ns-tcmd/tc-fc-report-0:APDATA/FCMD/SND/FCUSER/${dataname} ${rcvd}/${dataname}
[ $? -eq 0 ] || ERROR_EXIT "対象データがありません"


#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0
