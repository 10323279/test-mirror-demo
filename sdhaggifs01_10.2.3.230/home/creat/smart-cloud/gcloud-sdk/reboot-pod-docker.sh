#!/bin/bash -xv
#
#
# Written by zhangqiang / Date : 20220613
HOME=/root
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


# 引き数の確認
[ $# -lt 1 ] && exit 1

# 変数の定義
podname=$1    


#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////

# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

kubectl rollout restart StatefulSet ${podname}
[ $? -ne 0 ] && ERROR_EXIT

#起動完了チェック

   result=false
   n=0
   while (($n<18))
   do
       if [ `kubectl get pod --no-headers |grep "Running"|grep ${podname} |wc -l` -lt 1 ]
         then 
	       sleep 10
               n=$(($n+1))
	       continue
       else		   
	       result=true
               break
       fi
   done

if [ ${result} =  "false" ]
  then
     exit 1
fi

# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT

# 終了
#rm -rf ${tmp}-* &>/dev/null
exit 0


