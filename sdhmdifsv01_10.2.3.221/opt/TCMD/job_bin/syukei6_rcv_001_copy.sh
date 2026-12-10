#!/bin/bash
#
# syukei6_rcv_001_copy.sh >>> 138から出力したファイルを外部のFTPサーバーに転送する
#
# Written by : lv.xuanxuan(TRE-CHINA) /Date : 2022.05.01

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export LANG=ja_JP.UTF-8
# 変数の定義
systemid=SKS
logd=$(dirname $(readlink -f $0))'/'${systemid}/LOG                # ログディレクトリ
tmp=/tmp/$(date +%Y%m%d)_$(date +%H%M%S)_$$                        #一時ディレクトリ
sday=$(date +%Y%m%d)                                               #処理日付
ydya=$(date -d '1 days ago' +%Y%m%d)
stime=$(date +%Y%m%d%H%M%S)                                        #処理時間

# 開始時刻の記録
#echo "${HOSTNAME} $(basename $0) START: $(date +%Y%m%d%H%M%S)" 

if [ "${systemid}" = "" ] ;then
        echo "[ERROR]:システム識別IDを設定してください."
        exit 1
fi
#ログディレクトリ確認
[ -d ${logd} ] || mkdir -p ${logd}

# 走行ログの記録
echo   "${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2>&1> ${logd}/LOGXV.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$

#/////////////////////////////////////////////////////////////////////////
# 配信
#/////////////////////////////////////////////////////////////////////////

scvSVIP=10.100.1.241
#scvSVIP=10.100.2.85
rcvfiledir=/share/TCMDshare/RUN01/OSYSIF/SEND/SKS/MAST
#rcvfiledir=/tmp/xx
outfiledir=/share/TCMDshare/RUN01/OSYSIF/SEND/SKS/MAST

sshpass -p __REDACTED__ ssh tcmd@${scvSVIP} ls ${rcvfiledir}/* > ${tmp}-${mst}
#if [ -s ${tmp}-${mst} ] ; then
   sshpass -p __REDACTED__ scp tcmd@${scvSVIP}:${rcvfiledir}/* ${outfiledir}/
   sshpass -p __REDACTED__ ssh tcmd@${scvSVIP} rm ${rcvfiledir}/*
#fi

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
#echo "${HOSTNAME} $(basename $0) END: $(date +%Y%m%d%H%M%S)"
# 終了

#echo "3日間転送ログのみを維持する"
find ${logd} -mtime +3 -type f -exec rm -rf {} \;

if [ -e $tmp-ERROR ] ; then
   errcnt=1
fi
rm -rf ${tmp}* 2>/dev/null

exit ${errcnt}
