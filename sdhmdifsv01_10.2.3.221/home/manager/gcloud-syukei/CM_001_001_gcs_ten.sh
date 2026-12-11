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
#echo   "${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
#exec 2>&1> ${logd}/LOGXV.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$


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
[ -d ${optt}/${sday}/${systemid}/${filedir} ] || mkdir -p ${backfiledir}
#----------

#echo ${outfiledir}${outfilename}.END
#/////////////////////////////////////////////////////////////////////////
#出力ファイル判断
#/////////////////////////////////////////////////////////////////////////
if [ -e ${outfiledir}${outfilename}.END ] ; then
    mv ${outfiledir}${outfilename}.END ${outfiledir}${outfilename}_${stime}.END
        mv ${outfiledir}${outfilename}.CSV ${outfiledir}${outfilename}_${stime}.CSV
fi

#echo "$(ls -l ${outfiledir} | grep "${outfilename}" | grep "END" | wc -l )"
# | grep "${outfilename}_*.END" | wc -l )" 
if [ "$(ls -l ${outfiledir} | grep "${outfilename}" | grep "END" | wc -l )" = "0" ] ;then
        echo "[ERROR]:${outfilename}のENDファイルは存在しない"
        exit 1
fi


#/////////////////////////////////////////////////////////////////////////
# 配信リスト作成
#/////////////////////////////////////////////////////////////////////////

# 送信コントロールリスト初期化
# 1:送信元パス 2.送信元BKパス 3:送信先パス 4:gcsパス
echo ${outfiledir} ${backfiledir} ${ftpdir} ${gcsdir}> $tmp-list

cat $tmp-list


###-------------------------------------------------------------###
###------------------------ FTP送信処理 ------------------------###
###-------------------------------------------------------------###
cat $tmp-list                                                                   |
#  1:送信元パス 2.送信元BKパス 3:送信先パス 4:gcsパス 
while read sndd stockd ftpdir gcsdir ; do
    # １．送信元パス下の送信対象ファイル(.END付け)リスト作成
    echo ${sndd}${outfilename}_*.END                                                            |
    awk '{for(i=1;i<=NF;i++) print $i;}'                                                                        |
    awk '$1!="'${sndd}'*.END"'                                          |
    sed  's/\.END//g'                                                           |
    sort                                                                        |
    while read fileName; do
        path=$(dirname ${fileName}.END)
                fileEnd=$(basename ${fileName}.END)

                        #圧縮なし
                        file=$(basename ${fileName}.CSV)
                        if [ ! -f "${sndd}${file}" ] ; then 
                         touch  $tmp-ERROR
                         echo "[ERROR]:送信ファイル：${sndd}${file}が存在していません。" 
                         continue
                        fi 
                        #ZIP
                        if [ ${compress} -eq 1 ] ;then
                                zip -r ${fileName}.zip ${fileName}.CSV
                                file=$(basename ${fileName}.zip)
                        fi
                        if [ ${compress} -eq 2 ] ;then
                                cd ${path}
                                gzip -c ${file} > ${fileName}.CSV.gz
                                cd - > /dev/null
                                file=$(basename ${fileName}.CSV.gz)
                        fi
                #圧縮ファイルチェック
                if [ ! -f "${sndd}${file}" ]; then 
                     touch      $tmp-ERROR
                         echo "[ERROR]:送信ファイル：${sndd}${file}が存在していません。" 
                         continue
                fi 

    :;done
	
	# ３．ファイルの送信起動
        
        rclone copy -v ${sndd} --include "${outfilename}_*.{gz,END}" ${gcsdir}/
        # 成功チェック
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗した"  ;continue ; }

        #docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'"${gcsdir} --include ${outfilename}_*"'" "'${svname}'" "'${ftpdir}'"'   i
        docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh '"'${gcsdir} --include \"'${outfilename}_*'\" '"' "'${svname}'" "'${ftpdir}'"' < /dev/null
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗���た"  ;continue ; }

        #

        # ５．転送成功後、ローカルの.END削除、また送信済みデータバックアップする
         cd ${sndd} 
         for name in `ls ${outfilename}_*.CSV`;do mv $name ${stockd}${outfilename}_*.CSV.$(date +%Y%m%d%H%M%S);done
         cd - > /dev/null       
         #mv ${sndd}${outfilename}_*.CSV ${stockd}${outfilename}_*.CSV.$(date +%Y%m%d%H%M%S)
            if [ $? -ne 0 ] ;then
                  touch $tmp-ERROR
                  echo "[ERROR]:${fileName}がバックアップ失敗になります。" 
                  [ -d ${sndd}/BACKERROR ] || mkdir -p ${sndd}/BACKERROR/
                  mv ${sndd}${outfilename}_*.CSV ${sndd}/BACKERROR/
            fi
         rm -f ${sndd}${outfilename}_*.*
:;done


#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END: $(date +%Y%m%d%H%M%S)"
# 終了

#echo "3日間転送ログのみを維持する"
find ${logd} -mtime +3 -type f -exec rm -rf {} \;

if [ -e $tmp-ERROR ] ; then
   errcnt=1
fi
rm -rf ${tmp}-* 2>/dev/null

exit ${errcnt}
