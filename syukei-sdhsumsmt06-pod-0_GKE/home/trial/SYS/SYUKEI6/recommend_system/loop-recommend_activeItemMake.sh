#!/bin/bash -xv
#
# ロットでファイルを作成する
#
HOME=/home/creat
shld=/tmp
# 走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8
sday=$(date +%Y%m%d)
yday=$(date -d '-1 days' +%Y%m%d)                         # 日付
# mkdir -p log
start_time=`date +%s`
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
dhome=/home/creat/SYS/SYUKEI6/recommend_system
dir=/home/creat/SYS/SYUKEI6/recommend_system/activeItem
dirmoto=/home/creat/SYS/SYUKEI6/recommend_system/activeItem/$sday

[ -e /tmp/fd1 ] || mkfifo /tmp/fd1
exec 3<>/tmp/fd1
rm -rf /tmp/fd1

for ((i=1;i<=10;i++))
do
   echo >&3
done

cat ${dir}/storeList|while read branch;
do
  read -u3
 {
    sleep 1

      # 店舗フォルダ作成
      if [ ! -d ${dirmoto}/${branch} ];then
        mkdir -p ${dirmoto}/${branch}
      fi

      rm -f ${dirmoto}/$branch/activeJan
      # 1.JAN
      # cat ${dir}/MST_ORDER_ACTIVEJAN_${sday}_detail    |
      awk '{if($2=="'${branch}'") print $3}' ${dir}/MST_ORDER_ACTIVEJAN_${sday}_detail >>${dirmoto}/$branch/activeJan
      [ $? -eq 0 ] || ERROR_EXIT    


    echo >&3
 }&
done
wait
stop_time=`date +%s`
echo "TIME:`expr $stop_time - $start_time`"
exec 3<&-
exec 3>&-

cd ${dir}
tar -zcvf activeItem${sday}.tgz $sday 
[ $? -ne 0 ] && ERROR_EXIT

rm -rf ${tmp}-* &>/dev/null