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


# 開始時刻の記録
echo "${HOSTNAME} $(basename $0) START: $(date +%Y%m%d%H%M%S)" 

if [ "${systemid}" = "" ] ;then
        echo "[ERROR]:システム識別IDを設定してください."
        exit 1
fi
#ログディレクトリ確認
[ -d ${logd} ] || mkdir -p ${logd}

# 走行ログの記録
#echo   "${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
#exec 2>&1> ${logd}/LOGXV.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$


#myconfig確認
if [[ -e ${myconfig} && "$(awk -F '[=]' '$1=="'${jobid}:CMDNAME'"{print $1;exit}' ${myconfig})" != "" ]] ; then
  #sh /opt/TCMD/job_bin/CM_001_001_gcs.sh $1 $2
  echo 'gcs'
else
  #sh /opt/TCMD/job_bin/CM_001_001.sh $1 $2
  echo 'idc'     
fi

