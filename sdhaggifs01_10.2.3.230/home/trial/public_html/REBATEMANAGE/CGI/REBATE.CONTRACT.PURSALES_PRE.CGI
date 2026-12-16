#!/bin/bash -xv
#
# REBATE.CONTRACT.PURSALES_PRE.CGI >>> 過去契約でリベート進捗データ取得
#
# Usage : REBATE.CONTRACT.PURSALES_PRE.CGI
#
# Written by liuxianfei /Date: 2019.07.01
#

logd=/home/trial/AP/REBATEMANAGE/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# パスの定義
PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

# 変数の定義
tmp=/tmp/$$-$(basename $0).$(date +%Y%m%d%H%M%S)
cgid=/home/trial/AP/REBATEMANAGE/CGI
shld=/home/creat/SYS/SYUKEI1
semd=/home/trial/AP/REBATEMANAGE/SEMAPHORE

# 引き数の確認
stime=$1

# パラメータ判定
[ $# -ne 1 ] && exit 1

# 起動時刻の記録
echo "${HOSTNAME} $(basename $0) ${sday} START $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT.${sday}
touch ${semd}/$(basename $0).${HOSTNAME}.START.${sday}

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////

#データ処理
${shld}/DATAMASTER_DAYRBT.REBATE.CONTRACT.PURSALES_PRE ${stime}

#実行成功するかどうか
echo $(plus ${PIPESTATUS[@]}) >${tmp}-list
cat ${tmp}-list

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) ${sday} END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT.${sday}
touch ${semd}/$(basename $0).${HOSTNAME}.END.${sday}

# 終了
rm -rf ${tmp}-* 2>/dev/null
exit 0
