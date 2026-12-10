#!/bin/sh

###################################################
# 指定ディレクトリ配下の全ファイルをFTP送信して、 #
# 送信先でのファイルサイズを確認する例            #
###################################################

# パスの定義
export LANG=ja_JP.UTF-8
# 環境読込
#. $HOME/cs_setenv.sh

##
# 引数チェック
#
if [ $# -ne 1 ]; then
	echo "Usage: "`basename $0` " prefix"
	exit 1
fi
FROM_PREFIX=$1

logd=/tmp

# 走行ログの記録
echo   "${logd}/LOG.${FROM_PREFIX}.$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2>${logd}/LOG.${FROM_PREFIX}.$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 今日の日付
sday=$(date +%Y%m%d)
stime=$(date +%Y%m%d%H%M%S)
tmp=/tmp/${FROM_PREFIX}.$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 送信元
FROM_DIR="/share/TCMDshare/RUN01/OSYSIF/SEND/ACC/TRAN"
FROM_END_SUFFIX=".END"
FROM_DATA_SUFFIX=".csv"

# 保存先
SAVE_DIR="/share/TCMDshare/RUN01/OSYSIF/SENT/$sday/ACC/TRAN"

# 送信先
#FTPIP=10.100.1.99
#FTPUSER=creat
#FTPPWD=__REDACTED__
FTPDIR=ACC
#TO_END_FILE="ACC_TRAN.END"	# TODO 固定名で良いか？
GCSDIR=gs:snd-trc-dwh-prd/SDHSUMSMT01/RCV/FTP/ACC
SERVERNAME=sdhsumsmt01
# FTPクライアントPG
# FTP=$CS_HOME/app_bin/sm_ftp.pl

##########################
# メイン処理ここから開始 #
##########################
SVIP=10.2.3.99
sshpass -p __REDACTED__ scp -r tcmd@${SVIP}:${FROM_DIR}/${FROM_PREFIX}* ${FROM_DIR}/
[ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${FROM_DIR}/${FROM_PREFIX}がscpで送信失敗した"  ; }

if [ "$(ls -l ${FROM_DIR} | grep "${FROM_PREFIX}" | grep "END" | wc -l )" = "0" ] ;then
	echo "[ERROR]:${FROM_DIR}/${FROM_PREFIX}のENDファイルは存在しない"
	exit 1
fi

FILE_NAME=$(ls ${FROM_DIR} | grep "${FROM_PREFIX}" | grep "END" | awk -F '.' '{print $1}')

#圧縮
cd ${FROM_DIR}
tar -zcvf ${FILE_NAME}.tar.gz ${FILE_NAME}

###送信
FILEEND=$(basename ${FILE_NAME}.END)
FILE=$(basename ${FILE_NAME}.tar.gz)

# 送信先ファイルチェック
#cat << FIN > $tmp-commandchk
#user ${FTPUSER} ${FTPPWD}
#cd ${FTPDIR}
#ls ${FILEEND}
#quit
#FIN
# 受信用コマンドファイル作成
#cat << FIN > $tmp-command
#user ${FTPUSER} ${FTPPWD}
#cd ${FTPDIR}
#lcd ${FROM_DIR}
#bin
#put ${FILE}
#quit
#FIN
# END用コマンドファイル作成
#cat << FIN > $tmp-commandend
#user ${FTPUSER} ${FTPPWD}
#cd ${ftpdir}
#lcd ${FROM_DIR}
#bin
#put ${FILEEND}
#quit
#FIN

# ２．送信先ﾌｧｲﾙ存在チェック
#ftp -i -n -v ${FTPIP} < $tmp-commandchk > ${tmp}-ftpretchk 2>&1
#ftp_kekkachk=$(cat ${tmp}-ftpretchk | grep ${FILEEND} | wc -l )
ftp_kekkachk=$(rclone ls ${GCSDIR}|grep ${FILEEND}| wc -l )
# 成功チェック
[ ${ftp_kekkachk} -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:送信対象${FILEEND}がすでに存在する" ; continue ; }

# ３．ファイルの送信起動
#ftp -i -n -v ${FTPIP} < $tmp-command > ${tmp}-ftpret 2>&1
# FTP実施結果から "226 Transfer complete." の行数を取得する
#ftp_kekka=$(cat ${tmp}-ftpret | grep '^226 Transfer complete' |  wc -l )
rclone copy -v ${FROM_DIR}/${FILE} ${GCSDIR}/
[ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${FILE}が送信失敗した"  ;continue ; }

docker exec -i cloud-syukei /bin/bash -c 'cd /usr/local/gcscopy && ./startup.sh "'${GCSDIR}/${FILE}'" "'${SERVERNAME}'" "'${FTPDIR}'"' < /dev/null
[ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${FILE}が送信失敗���た"  ;continue ; }
#if [ ${ftp_kekka} -eq 0 ] ;then
#		ftp_kekka=$(cat ${tmp}-ftpret | grep '226 File receive OK' |  wc -l )
#fi	
# 成功チェック
#[ ${ftp_kekka} -ne 1 ] && { touch $tmp-ERROR ; echo "[ERROR]:${FILE}が送信失敗した"  ;continue ; }

# ４．送信終了ファイルの送信起動
#ftp -i -n -v ${FTPIP} < $tmp-commandend > ${tmp}-ftpretend 2>&1
# FTP実施結果から "226 Transfer complete." の行数を取得する
#ftp_kekkaend=$(cat ${tmp}-ftpretend | grep '^226 Transfer complete' |  wc -l )
#if [ ${ftp_kekkaend} -eq 0 ] ;then
#		ftp_kekkaend=$(cat ${tmp}-ftpretend | grep '226 File receive OK' |  wc -l )
#fi	
# 成功チェック
#[ ${ftp_kekkaend} -ne 1 ] && { touch $tmp-ERROR ; echo "[ERROR]:${FILEEND}が送信失敗した" ;continue ; }

# 全て送信成功したら、送信済みディレクトリに移す
mkdir -p $SAVE_DIR
chmod 0775 $SAVE_DIR
mv -f ${FROM_DIR}/${FILE_NAME} ${SAVE_DIR}/
mv -f ${FROM_DIR}/${FILEEND} ${SAVE_DIR}/
rm ${FROM_DIR}/${FILE_NAME}.tar.gz

#IFサーバーファイル削除
sshpass -p __REDACTED__ ssh tcmd@${SVIP} mkdir -p ${SAVE_DIR}
sshpass -p __REDACTED__ ssh tcmd@${SVIP} chmod 0775 ${SAVE_DIR}
sshpass -p __REDACTED__ ssh tcmd@${SVIP} mv -f ${FROM_DIR}/${FROM_PREFIX}* ${SAVE_DIR}/
[ $? -eq 0 ] || { touch $tmp-ERROR ; echo "[ERROR]:${FROM_DIR}/${FROM_PREFIX}が削除失敗"  ; }

exit 0
