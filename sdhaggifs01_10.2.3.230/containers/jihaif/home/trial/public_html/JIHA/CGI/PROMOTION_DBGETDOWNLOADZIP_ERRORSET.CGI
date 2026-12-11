#!/bin/bash -xv
# PROMOTION_DBGETDOWNLOADZIP_ERRORSET.CGI >>> 設定データ発注単位比較csvダウンロード用
# Usage : PROMOTION_DBGETDOWNLOADZIP_ERRORSET.CGI <lable> <usercd> <themecd> <markcd> <startdate> <startdate>
# データ
# filename: 00022462.CSV
# 機能説明
# 　　画面から直接保存したファイルをダウンロードする
#http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DBGETDOWNLOADZIP_ERRORSET.CGI?lable=GROUPVOLUME_ERRORSET&usercd=10004314&themecd=21&markcd=0&startdate=_&enddate=_
#
#http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DOWNLOAD.CGI?dir=GROUPVOLUME_ERRORSET&name=GROUPVOLUME_ERRORSET_10004314.csv.zip
#/作成課題：50501001.(自動発注)ﾌﾟﾛﾓｰｼョﾝ再構築
#/作成時間：20200722
#/作成者　：jianghuifen
#/作成内容：設定データ発注単位比較csvダウンロード用
#/755権限の変更

# 走行ログの記録
logd=/home/trial/AP
#echo   "${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
#exec 2> ${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
exec 2>/dev/null  #本番稼働時、是非ＬＯＧを記録しないで、上記の2行をコメントする

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
#export PATH=/home/SMART_TRIAL:/home/SMART:$PATH
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:/${PATH}
export LANG=ja_JP.UTF-8

#LV3読めるため
source /home/trial/.bashrc
export HOME=/home/trial
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
download=/home/trial/APDATA/PROMOTION_DOWNLOAD
jobcon=${SMART_JOBCON}
tbld=/${jobcon}/TBL
dbgetlist=LIST.PROMOTIONDBGET_PG.WEBSELECT.IF
sys=/home/trial/SYS

# エラー時の終了処理定義
ERROR_TOUCH(){
  echo "SHELL実行間違った"
  exit 1
}

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
#QUERY_STRING="dir=SALESRECOVER&filename=.CSV"
echo ${QUERY_STRING} |qsstr     >${tmp}-query

lable=$(readvalue -u "lable" ${tmp}-query)                             #ラベル名
#parameter=$(cat ${tmp}-data|readvalue -u "parameter" |sed 's/@/ /g')  #Usercd@YYYYMMDDHHMMSS
usercd=$(readvalue -u "usercd" ${tmp}-query)
themecd=$(readvalue -u "themecd" ${tmp}-query)                         #themcd
markcd=$(readvalue -u "markcd" ${tmp}-query)                          #markcd
startdate=$(readvalue -u "startdate" ${tmp}-query)                    #陳列量開始日
enddate=$(readvalue -u "enddate" ${tmp}-query)                        #陳列量終了日

# ヘッダ出力
echo "Content-type:text/plain;charset=UTF-8"
echo ""

#SEHLL
shellgroupset=CHUPDATE_GROUPVOLUME_ERRORSET.PROMOTION.DOWNLOAD
shellstoreset=CHUPDATE_VOLUMESETBYSTORE_ERRORSET.PROMOTION.DOWNLOAD

rm -fr ${download}/${lable}/${lable}_${usercd}.csv.zip

#SEHLL実行
if [ ${lable} == "GROUPVOLUME_ERRORSET" ];then
    ${sys}/${shellgroupset} ${lable} ${usercd} ${themecd} ${markcd}
   [ $? -eq 0 ] ||ERROR_TOUCH
elif [ ${lable} == "VOLUMESETBYSTORE_ERRORSET" ];then
    ${sys}/${shellstoreset} ${lable} ${usercd} ${themecd} ${markcd} ${startdate} ${enddate}
     [ $? -eq 0 ] ||ERROR_TOUCH
else
    echo "${lable} 間違った"
    ERROR_TOUCH
fi
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

# CSVのZIP作成
#rm -fr ${download}/${lable}/${lable}_${usercd}.csv.zip
cd ${download}/${lable}
zip -mq ${download}/${lable}/${lable}_${usercd}.csv.zip ${lable}_${usercd}.csv #-mファイルの移動、元ファイルがなくなります。
outfile=${download}/${lable}/${lable}_${usercd}.csv.zip
echo ${outfile}
#cat ${download}/${dir}/${dir}_${usercd}.csv.zip

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


# 終了
rm -rf ${tmp}-* &>/dev/null
exit 0
