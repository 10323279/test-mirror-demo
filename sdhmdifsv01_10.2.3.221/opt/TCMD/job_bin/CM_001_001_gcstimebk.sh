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
        echo "step1:"$(date +%Y%m%d%H%M%S)
        path=$(dirname ${fileName}.END)
                fileEnd=$(basename ${fileName}.END)
                echo ${fileName}
                echo ${fileEnd}
                if [ "${fileextension}" = "DIR" ] ;then
                        #DIR存在するかのチェック欠落　後追加
                        zipfiledir=${fileEnd%.*}
                        if [ ! -d "${path}/${zipfiledir}" ] ; then 
                         touch  $tmp-ERROR
                         echo "[ERROR]:送信DIR：${path}/${zipfiledir}が存在していません。" 
                         continue
                        fi
                        if [ ${compress} -eq 1 ] ;then
                                cd ${path}
                                zip -r ${fileName}.zip ${zipfiledir}
                                cd - > /dev/null
                                file=$(basename ${fileName}.zip)
                        else
                                if [ ${compress} -eq 2 ] ;then
                                cd ${path}
                                tar -zcvf ${zipfiledir}.tar.gz ${zipfiledir} > /dev/null
                                cd - > /dev/null
                                file=$(basename ${fileName}.tar.gz)
                                fi
                        fi
                else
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
                        #gz
                        if [ ${compress} -eq 2 ] ;then
                                cd ${path}
                                gzip -c ${file} > ${fileName}.CSV.gz
                                cd - > /dev/null
                                file=$(basename ${fileName}.CSV.gz)
                        fi
                fi
                #圧縮ファイルチェック
                if [ ! -f "${sndd}${file}" ]; then 
                     touch      $tmp-ERROR
                         echo "[ERROR]:送信ファイル：${sndd}${file}が存在していません。" 
                         continue
                fi 
    echo "step2:"$(date +%Y%m%d%H%M%S)
    # ２．送信先ﾌｧｲﾙ存在チェック
      
		ftp_kekkachk=$(rclone ls ${gcsdir}|grep ${fileEnd}| wc -l )
        # 成功チェック
        [ ${ftp_kekkachk} -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:送信対象${fileEnd}がすでに存在する" ; continue ; }

        # ３．ファイルの送信起動
		
		rclone copy -v ${sndd}/${file} ${gcsdir}/
        # 成功チェック
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗した"  ;continue ; }
        echo "step3:"$(date +%Y%m%d%H%M%S)
        docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'${gcsdir}/${file}'" "'${svname}'" "'${ftpdir}'"' < /dev/null
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗���た"  ;continue ; }
        echo "step4:"$(date +%Y%m%d%H%M%S)
        # ４．送信終了ファイルの送信起動
        rclone copy -v ${sndd}/${fileEnd} ${gcsdir}/
        # 成功チェック
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${fileEnd}が送信失敗した" ;continue ; }
        echo "step5:"$(date +%Y%m%d%H%M%S)
        docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'${gcsdir}/${fileEnd}'" "'${svname}'" "'${ftpdir}'"' < /dev/null
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗���た"  ;continue ; }
        echo "step6:"$(date +%Y%m%d%H%M%S)
        # ５．転送成功後、ローカルの.END削除、また送信済みデータバックアップする
        if [ "${fileextension}" = "DIR" ] ;then          
                mv ${path}/${file} ${stockd}$(basename ${file}).$(date +%Y%m%d%H%M%S)
                if [ $? -ne 0 ] ;then
                        touch $tmp-ERROR
                        echo "[ERROR]:${file}がバックアップ失敗になります。" 
                        [ -d ${path}/BACKERROR ] || mkdir -p ${path}/BACKERROR/
                        mv ${path}/${file} ${path}/BACKERROR/
                fi
                rm -rf ${fileName}*
        else
                mv ${fileName}.CSV ${stockd}$(basename ${fileName}.CSV).$(date +%Y%m%d%H%M%S)
                if [ $? -ne 0 ] ;then
                        touch $tmp-ERROR
                        echo "[ERROR]:${fileName}がバックアップ失敗になります。" 
                        [ -d ${path}/BACKERROR ] || mkdir -p ${path}/BACKERROR/
                        mv ${fileName}.CSV ${path}/BACKERROR/
                fi
                rm -f ${fileName}.*
        fi
        echo "step7:"$(date +%Y%m%d%H%M%S)
    :;done
:;done


#gcsへ転送
#docker run -it -e GCSDIR="${gcsdir}" -e SVNAME="{svname}" cloud-syukei:v2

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
