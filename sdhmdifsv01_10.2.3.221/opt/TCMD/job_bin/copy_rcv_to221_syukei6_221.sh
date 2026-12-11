#!/bin/bash -xv
#
# copy_rcv_to221_syukei6.sh  >>> syukei6へRCVデータを取る
# Usage : copy_rcv_to221_syukei6.sh
#
# Written by lv.xuanxuan / Date : 20220516

HOME=/home/creat
# 走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

# 引き数の確認
if [ $# -eq 1 ] ; then
  sday=$1
else
  sday=$(date +%Y%m%d)
fi
yday=$(sdate ${sday}d/-1)

# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
datad=/tmp/SYUKEI6/SKS
smin=$(date +%Y%m%d%H%M%S)
sndd=/share/TCMDshare/RUN01/OSYSIF/SEND/SKS/MAST
ip=10.2.7.186
sndd=/tmp

# エラー時の終了処理定義
ERROR_EXIT(){
  echo "exit 1"
  exit 1
}

#/////////////////////////////////////////////////////////////////////////
# 開始処理
#/////////////////////////////////////////////////////////////////////////
#cloudへコピー完了履歴
[ -d ${datad} ] || mkdir -p ${datad}

copy_data(){
   day=$1
   touch ${datad}/${day}.his
   #今回コピー対象場所確認
   [ -d ${tmp}/syukei6/${day} ] || mkdir -p ${tmp}/syukei6/${day}
   #集計6から、RCVデータを取る
   ssh creat@${ip} ls /RCV/STOCK/SKS/MST/${day}/*  | tov | sed 's/\// /g' |selcol -cNF > ${tmp}-${day}.his

   #1.RCVファイル 2.取り時間
   kuniq -k1 ${datad}/${day}.his                    |
   hejoin -k1 -v - ${tmp}-${day}.his                > ${tmp}-rcvlist
   [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

   if [ -s ${tmp}-rcvlist ] ; then

   #1.RCVファイル
   cat ${tmp}-rcvlist                               |
   while read file ; do
      scp creat@${ip}:/RCV/STOCK/SKS/MST/${day}/${file} ${tmp}/syukei6/${day}/
      [ $? -ne 0 ] && continue ;
   :;done

   ls ${tmp}/syukei6/${day}/*    |tov               > ${tmp}-list
   ls ${tmp}/syukei6/${day}/*.gz |tov               > ${tmp}-copylist
   if [ -s ${tmp}-copylist ] ; then
      gunzip -f ${tmp}/syukei6/${day}/*.gz
      [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

      cp ${tmp}/syukei6/${day}/* ${sndd}/
      [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
   fi
   
   cat ${tmp}-list | sed 's/\// /g' |selcol -cNF    |
   awk '{print $1,"'${smin}'"}'                     >> ${datad}/${day}.his
   [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
   rm -rf ${tmp}/syukei6/${day}
   fi
}

copy_data ${yday}
copy_data ${sday}

#///////////////////////////////////////////////////////////////////////
# 終了処理
#////////////////////////////////////////////////////////////////////////
# 終了時刻の記録

# 終了
rm -rf ${tmp}* 2>/dev/null
echo "exit 0"
exit 0 

