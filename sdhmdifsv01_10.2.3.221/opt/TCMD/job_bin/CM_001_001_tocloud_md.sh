#!/bin/bash
#
# CM_FTP_XXX >>> 数理のジョブコントローラから出力したファイルを外部のFTPサーバーに転送する
#
# Written by : HanGuowei(TRE-CHINA) /Date : 03 Dec. 2015


#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export LANG=ja_JP.UTF-8
# 変数の定義
systemid=$1
jobid=$2        
tbld=$(dirname $(readlink -f $0))'/'${systemid}
logd=$(dirname $(readlink -f $0))'/'${systemid}/LOG                # ログディレクトリ
myconfig=${tbld}'/myconfig-gcs'                                                                                # コンフィグファイル
tmp=/tmp/${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$               #一時ディレクトリ
sday=$(date +%Y%m%d)                                               #処理日付
stime=$(date +%Y%m%d%H%M%S)                                        #処理時間
#logfile=${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$

#touch ${logfile}

# 開始時刻の記録
echo "${HOSTNAME} $(basename $0) START: $(date +%Y%m%d%H%M%S)" 

if [ "${systemid}" = "" ] ;then
        echo "[ERROR]:システム識別IDを設定してください."
        exit 1
fi
#ログディレクトリ確認
[ -d ${logd} ] || mkdir -p ${logd}

# 走行ログの記録
echo   "${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2>&1> ${logd}/LOGXV.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$


#myconfig確認
if [ ! -e ${myconfig} ] ; then
 echo "[ERROR]:"${myconfig}"が存在しない." 
 #echo "[ERROR]:"${stime}${myconfig}"が存在しない." 
 exit 1
else
        :
fi

if [ "$(awk -F '[=]' '$1=="'${jobid}:CMDNAME'"{print $1;exit}' ${myconfig})" = "" ] ;then
    echo "[ERROR]:JobIDはコンフィグファイルに存在しない。" 
        exit 1
fi
##############################################################
# 
# config 配置情報を取る 
# 
#############################################################
commandname=$(awk -F '[=]' '$1=="'${jobid}:CMDNAME'"{print $2;exit}' ${myconfig})
filedir=$(awk -F '[=]' '$1=="'${jobid}:FILEDIR'"{print $2;exit}' ${myconfig})
outfilename=$(awk -F '[=]' '$1=="'${jobid}:FILENAME'"{print $2;exit}' ${myconfig})
compress=$(awk -F '[=]' '$1=="'${jobid}:COMPRESS'"{print $2;exit}' ${myconfig})
optd=$(awk -F '[=]' '$1=="COMMON:OPTD"{print $2;exit}' ${myconfig})
optt=$(awk -F '[=]' '$1=="COMMON:OPTT"{print $2;exit}' ${myconfig})

ftpdir=$(awk -F '[=]' '$1=="'${jobid}:FTPDIR'"{print $2;exit}' ${myconfig})
fileextension=$(awk -F '[=]' '$1=="'${jobid}:EXTENSION'"{print $2;exit}' ${myconfig})
gcsdir=$(awk -F '[=]' '$1=="'${jobid}:GCSDIR'"{print $2;exit}' ${myconfig})
svname=$(awk -F '[=]' '$1=="'${jobid}:SVNAME'"{print $2;exit}' ${myconfig})

if [ "${ftpdir}" = "" ] ;then
        ftpdir=$(awk -F '[=]' '$1=="COMMON:FTPDIR"{print $2;exit}' ${myconfig})
fi

if [ "${gcsdir}" = "" ] ;then
        gcsdir=$(awk -F '[=]' '$1=="COMMON:GCSDIR"{print $2;exit}' ${myconfig})
fi


#outfiledir=${optd}/${sday}/${systemid}/${filedir}/
outfiledir=${optd}/${systemid}/${filedir}/
backfiledir=${optt}/${sday}/${systemid}/${filedir}/

#送信したファイルを日別ディレクトリ＋タイムスタンプ付きファイル名に移動させる
#[ -d ${optt}/${sday}/${systemid}/${filedir} ] || mkdir -p ${backfiledir}
#----------

#echo ${outfiledir}${outfilename}.END
#/////////////////////////////////////////////////////////////////////////
#出力ファイル判断
#/////////////////////////////////////////////////////////////////////////
#echo "$(ls -l ${outfiledir} | grep "${outfilename}" | grep "END" | wc -l )"
# | grep "${outfilename}_*.END" | wc -l )" 
#if [ "$(ls -l ${outfiledir} | grep "${outfilename}" | grep "END" | wc -l )" = "0" ] ;then
#        echo "[ERROR]:${outfilename}のENDファイルは存在しない"
#        exit 1
#fi

#/////////////////////////////////////////////////////////////////////////
# 配信
#/////////////////////////////////////////////////////////////////////////
sshpass -p __REDACTED__ scp tcmd@10.2.3.170:${outfiledir}${outfilename}* ${outfiledir}

[ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${outfilename}がscpで送信失敗した"  ; exit 1 ; }

sshpass -p __REDACTED__ ssh tcmd@10.2.3.170 "/opt/TCMD/job_bin/CM_001_001_backup.sh* ${outfiledir} ${outfilename} ${backfiledir}"

[ $? -eq 0 ] ||{ touch $tmp-ERROR ; echo "[ERROR]:${outfilename}がscpで送信失敗した"  ;  exit 1 ; }
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END: $(date +%Y%m%d%H%M%S)"
# 終了

#echo "3日間転送ログのみを維持する"
find ${logd} -mtime +3 -type f -exec rm -rf {} \;
rm -rf ${tmp}-* 2>/dev/null
exit 0
