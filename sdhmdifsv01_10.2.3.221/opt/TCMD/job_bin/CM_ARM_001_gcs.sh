#!/bin/bash
#
# CM_FTP_XXX >>> 数理のジョブコントローラから出力したファイルを外部のFTPサーバーに転送する
#
# Written by : xingfengzhang(TRE-CHINA) /Date : 14 Jun. 2016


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
myconfig=${tbld}'/myconfig-gcs'									   # コンフィグファイル
tmp=/tmp/${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$               #一時ディレクトリ
sday=$(date +%Y%m%d)                                               #処理日付
stime=$(date +%Y%m%d%H%M%S)                                        #処理時間

if [ "${systemid}" = "" ] ;then
	echo "[ERROR]:システム識別IDを設定してください。"
	exit 1
fi
#ログディレクトリ確認
[ -d ${logd} ] || mkdir -p ${logd}

# 走行ログの記録
echo   "${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2>&1> ${logd}/LOG.${jobid}.$(date +%Y%m%d)_$(date +%H%M%S)_$$

#myconfig確認
if [ ! -e ${myconfig} ] ; then
 echo "[ERROR]:"${myconfig}"が存在しない"
 echo "[ERROR]:"${stime}${myconfig}"が存在しない" 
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
ftpip=$(awk -F '[=]' '$1=="'${jobid}:FTPIP'"{print $2;exit}' ${myconfig})
ftpuser=$(awk -F '[=]' '$1=="'${jobid}:FTPUSER'"{print $2;exit}' ${myconfig})
ftppwd=$(awk -F '[=]' '$1=="'${jobid}:FTPPWD'"{print $2;exit}' ${myconfig})
ftpdir=$(awk -F '[=]' '$1=="'${jobid}:FTPDIR'"{print $2;exit}' ${myconfig})
gcsdir=$(awk -F '[=]' '$1=="'${jobid}:GCSDIR'"{print $2;exit}' ${myconfig})
svname=$(awk -F '[=]' '$1=="'${jobid}:SVNAME'"{print $2;exit}' ${myconfig})

if [ "${ftpip}" = "" ] ;then
	ftpip=$(awk -F '[=]' '$1=="COMMON:FTPIP"{print $2;exit}' ${myconfig})
fi		
if [ "${ftpuser}" = "" ] ;then
	ftpuser=$(awk -F '[=]' '$1=="COMMON:FTPUSER"{print $2;exit}' ${myconfig})
fi
if [ "${ftppwd}" = "" ] ;then
	ftppwd=$(awk -F '[=]' '$1=="COMMON:FTPPWD"{print $2;exit}' ${myconfig})
fi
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
# 開始時刻の記録
echo "${HOSTNAME} $(basename $0) START $(date +%Y%m%d%H%M%S)" 

#/////////////////////////////////////////////////////////////////////////
# 配信リスト作成
#/////////////////////////////////////////////////////////////////////////

# 送信コントロールリスト初期化
# 1:送信元パス 2.送信元BKパス 3:送信先IP 4:FTPユーザ 5:FTPパスワード 6:送信先パス
echo ${outfiledir} ${backfiledir} ${ftpip} ${ftpuser} ${ftppwd} ${ftpdir}> $tmp-list

###-------------------------------------------------------------###
###------------------------ FTP送信処理 ------------------------###
###-------------------------------------------------------------###
cat $tmp-list                                                                	|
# 1:送信元パス 2.送信元BKパス 3:送信先IP 4:FTPユーザ 5:FTPパスワード 6:送信先パス
while read sndd stockd rhost ftpuser ftppw ftpdir ; do
    # １．送信元パス下の送信対象ファイル(.END付け)リスト作成
    echo ${sndd}${outfilename}_${sday}_*.txt 								|
    awk '{for(i=1;i<=NF;i++) print $i;}'									|
    awk '$1!="'${sndd}${outfilename}_${sday}'_*.txt"' 						|
    #sed  's/\.END//g' 								|
    sort  									|
    while read fileName; do
        path=$(dirname ${fileName})
        if [ "${jobid}" != "SEIKYU_TMACB0200" ] ;then
          touch ${fileName}.END
        fi
		fileEnd=$(basename ${fileName}.END)
		#圧縮なし
		file=$(basename ${fileName})
		#ZIP
		if [ ${compress} -eq 1 ] ;then
			zip -rj ${fileName}.zip ${fileName}
			file=$(basename ${fileName}.zip)
		fi		
		#gz
		if [ ! -f "${sndd}${file}" ]; then 
			 echo "[ERROR]:送信ファイル：${sndd}${file}が存在していません。"
			 continue
		fi 
		if [ ${compress} -eq 2 ] ;then
		    cd ${path}
			gzip -c ${file} > ${fileName}.gz
			cd - > /dev/null
			file=$(basename ${fileName}.txt.gz)
		fi

	    # ２．送信先ﾌｧｲﾙ存在チェック
        ftp_kekkachk=$(rclone ls ${gcsdir}|grep ${fileEnd}| wc -l )
        # 成功チェック
        [ ${ftp_kekkachk} -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:送信対象${fileEnd}がすでに存在する" ; continue ; }

        # ３．ファイルの送信起動
        rclone copy -v ${sndd}/${file} ${gcsdir}/
        # 成功チェック
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗した"  ;continue ; }

        docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'${gcsdir}/${file}'" "'${svname}'" "'${ftpdir}'"' < /dev/null
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗���た"  ;continue ; }

        # ４．送信終了ファイルの送信起動
        if [ -e ${sndd}/${fileEnd} ] ;then
        rclone copy -v ${sndd}/${fileEnd} ${gcsdir}/
        fi
        # 成功チェック
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${fileEnd}が送信失敗した" ;continue ; }

        docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'${gcsdir}/${fileEnd}'" "'${svname}'" "'${ftpdir}'"' < /dev/null
        [ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${file}が送信失敗���た"  ;continue ; }

		# ５．転送成功後、ローカルの.END削除、また送信済みデータバックアップする
		mv ${fileName} ${stockd}$(basename ${fileName}).$(date +%Y%m%d%H%M%S)
		[ $? -eq 0 ] && rm -f ${fileName}.*

    :;done
:;done

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)"
# 終了

if [ -e $tmp-ERROR ] ; then
   errcnt=1
fi
rm -rf ${tmp}-* 2>/dev/null

exit ${errcnt}
