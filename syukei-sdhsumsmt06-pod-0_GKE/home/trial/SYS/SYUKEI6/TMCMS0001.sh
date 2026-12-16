#!/bin/bash -xv
#
# 処理名   : TMCMS0001.sh >>> 営業日取得(既存http://10.2.3.80/system/api/TMCMS0001を代わりに)
# Usage    : TMCMS0001.sh YYYYMMDDHHMMSS
#
# Author   : Lv.xuanxuan / Date : 2022-04-21
# Comment  : 営業日取得

#走行ログの記録
echo   "/home/creat/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> /home/creat/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:/${PATH}
export LANG=ja_JP.UTF-8

if [ $# -eq 1 ] ; then
   smin=$1
else
   smin=$(date +%Y%m%d%H%M%S)
fi

# 変数定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
logd=/home/creat/LOG
semd=/home/creat/SEMAPHORE
sday=${smin:0:8}

# エラー時のセマフォ処理定義
ERROR_EXIT(){
    touch ${semd}/$(basename $0).${HOSTNAME}.ERROR.${sday}
    exit 1
}

# 前回セマフォの消去
rm -rf ${semd}/$(basename $0).${HOSTNAME}.START.${sday}  \
       ${semd}/$(basename $0).${HOSTNAME}.END.${sday}    \
       ${semd}/$(basename $0).${HOSTNAME}.ERROR.${sday}

#起動時刻の記録
echo "${HOSTNAME} $(basename $0) ${sday} START $(date +%Y%m%d%H%M%S) ${smin}_${lv}_${data}_${mst}" >> ${logd}/UPCNT.${sday}
touch ${semd}/$(basename $0).${HOSTNAME}.START.${sday}
#/////////////////////////////////////////処理部////////////////////////////////////////////
#開始時刻の記録
#///////////////////////////////////////////////////////////////////////////////////////////

#GCS受信場所取得
echo ${sday}

#////////////////////////////////////////////////////////////////////////////////////////////
#終了時刻の記録
#////////////////////////////////////////////////////////////////////////////////////////////
echo "${HOSTNAME} $(basename $0) ${sday} END $(date +%Y%m%d%H%M%S) ${smin}_${lv}_${data}_${mst}" >> ${logd}/UPCNT.${sday}
touch ${semd}/$(basename $0).${HOSTNAME}.END.${sday}

rm -rf ${tmp}-* &>/dev/null
exit 0
