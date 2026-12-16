#!/bin/bash -xv
#
# clean_inactive_jan.sh >>> 非アクティブJANの照会
#
# Usage : clean_inactive_jan.sh
#
# Written by : gao.changshui / Date : 2025-08-05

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

#[ $# -eq 1 ] || exit 1
 
# 変数の定義
tmp=/tmp/$$-$_$(date +%Y%m%d%H%M%S)
logd=${HOME}/LOG
semd=${HOME}/SEMAPHORE
shld=/home/creat/WKSHL

#flg=$1 # 1:ure ,2:order ,3:tanaorosi ,4:sire
sday=$(date +%Y%m%d)  #対象日

# 開始時刻の記録
echo "${HOSTNAME} $(basename $0) START $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT
touch ${semd}/$(basename $0).${HOSTNAME}.START.${sday}

# エラー時の終了処理定義
ERROR_EXIT(){
           touch ${semd}/$(basename $0).${HOSTNAME}.ERROR.${sday}
           rm -rf ${tmp}-*
           exit 1
           }

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
server=192.168.1.146
db=PriceManage
user=biztalk
password=__REDACTED__

echo 'select distinct ProductCD from PriceManage.dbo.ProdRealList;' >$tmp-sqlfile

cat $tmp-sqlfile                                                         |
jd2s -s${server}:${db}:${user}:${password} -q -                          |
gzip -f                                                                  >${shld}/ProdRealList.gz
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT


#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT
touch ${semd}/$(basename $0).${HOSTNAME}.END.${sday}

# 終了
rm -rf ${tmp}-*
exit 0
