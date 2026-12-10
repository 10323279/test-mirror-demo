#!/bin/bash -xv
# PROMOTION_DBGETDOWNLOADZIP.CGI >>>個店 csvダウンロード作成
# Usage : PROMOTION_DBGETDOWNLOADZIP.CGI <dir> <filename> <dbgetfilename>
# データ
# filename: 00022462.CSV
# 機能説明
# 　　画面から直接保存したファイルをダウンロードする
#         http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DBGETDOWNLOADZIP.CGI?dir=GROUPVOLUMESET&inusercd=10004314&dbgetfilename=STD_PROMOTION_GROUPVOLUMESET_DOWNLOAD
#         http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DBGETDOWNLOADZIP.CGI?dir=VOLUMESETBYSTORE&inusercd=10004314&dbgetfilename=STD_PROMOTION_VOLUMESET_BY_STORE_DOWNLOAD
#         http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DBGETDOWNLOADZIP.CGI?dir=${pageName}&filename=${userCD}&dbgetfilename=${labename}
# 　　　　http://10.100.1.156/~trial/AUTOORDER/AUTOORDER.DOWNLOAD.CGI?dir=SALESRECOVER&filename=${userCD}.CSV
#/作成課題：50501001.(自動発注)ﾌﾟﾛﾓｰｼョﾝ再構築
#/作成時間：20200722
#/作成者　：jianghuifen
#/作成内容：ﾌﾟﾛﾓｰｼョﾝ大量データdownload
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

source /home/trial/.bashrc
export HOME=/home/trial
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
download=/home/trial/APDATA/PROMOTION_DOWNLOAD
jobcon=${SMART_JOBCON}
tbld=/${jobcon}/TBL
dbgetlist=LIST.PROMOTIONDBGET_PG.WEBSELECT.IF

# エラー時の終了処理定義
ERROR_TOUCH(){
  echo "データ取得エラーがある"
  exit 1
}

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
#QUERY_STRING="dir=SALESRECOVER&filename=.CSV"
echo ${QUERY_STRING} |qsstr     >${tmp}-query

dir=$(readvalue -u "dir" ${tmp}-query)             #ファイルの直前のディレクトリ
inusercd=$(readvalue -u "inusercd" ${tmp}-query)       #ファイル名前
label=$(readvalue -u "dbgetfilename" ${tmp}-query)       #DBGETファイル名

# ヘッダ出力
echo "Content-type:text/plain;charset=UTF-8"
#echo "Content-Disposition: attachment;charset=shif-jis; filename="$inusercd.csv
#echo "Content-Disposition: attachment; filename="$filename
#echo "Content-Disposition: attachment;"
echo ""

[ -e ${download}/${dir}/${dir}_${inusercd}.csv.zip ] && rm -fr ${download}/${dir}/${dir}_${inusercd}.csv.zip 


#DBGETデータ取得
# retry -r4 -w60 'jd2s_pg -P -s'10.100.1.44':'commondb':'__REDACTED__':'__REDACTED__' -q '/JIHAXM/TBL/DBGET_PG/STD_PROMOTION_GROUPVOLUMESETDOWNLOAD >${tmp}-dbdata 2>${tmp}-error-dbget
#//DBサーバー管理ファイル
cat /home/DB/SQLSVR_CONN                |
#1.SV区分 2.IP 3.ユーザ 4.パスワード
cln                                     |
awk '$1!~/^#/{print $1,$2,$3,$4}'       |
#1.SV区分 2.IP 3.ユーザ 4.パスワード
kuniq -k1,4                              >${tmp}-config-dbsv
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

#${usercd}代替
cat ${tbld}/DBGET_PG/${label}       |
sed 's/{usercd}/'${inusercd}'/g'          >${tmp}-dbget
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

#//データファイルのリスト作成
cat ${tbld}/${dbgetlist}                |
#1.表示ラベル 2.データ元(DBIPFLG) 3.DB 
cln                                     |
awk '$1!~/^#/&&$1=="'${label}'"{print}' |
#1.表示ラベル 2.データ元(DBIPFLG) 3.DB
#一つラベルは1件だけ有効する
head -1                                 |
hrjoin_default -k2 -i@ -M4 ${tmp}-config-dbsv - |
#1.表示ラベル 2.データ元(DBIPFLG) 3.IP 4.ユーザ 5.パスワード 6.DB
selcol -c1 -c3 -c6 -c4,5                |
#1.表示ラベル 2.IP 3.DB 4.ユーザ 5.パスワード
while read labelfile IP DB user password ;do

      #retry -r4 -w60 'jd2s_pg -P -s'${IP}':'${DB}':'${user}':'${password}' -q '${tbld}/DBGET_PG/${labelfile} >${tmp}-dbdata 2>${tmp}-error-dbget
      retry -r2 -w5 'jd2s_pg -P -s'${IP}':'${DB}':'${user}':'${password}' -q '${tmp}-dbget >${tmp}-dbdata_tmp 2>${tmp}-error-dbget
:;done
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

if [ -s ${tmp}-error-dbget ];then
  echo "データ取得エラーがある"
  exit 1
else

cat ${tmp}-dbdata_tmp                      |
awk '{$11=="_"?$11=$11:$11=$11*100;$12=="_"?$12=$12:$12=$12*100;print $0}' >${tmp}-dbdata
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

#CSVファイルを作成
mkdir -p ${download}/${dir}
echo "フォーマット 店舗CD 店舗名 テーマcd テーマ名 グループ明細 JAN 商品名 消化日数 標準陳列量 最大割合% 最小割合% 陳列量開始日 陳列量終了日 フラグ ユーザーCD ユーザー名"|
cat - ${tmp}-dbdata                    |
sed 's/\n/\n\r/g'                      |
sed 's/,/./g'                          |
sed 's/ /,/g'                          |
nkf -W8 -sxLw                          >${download}/${dir}/${dir}_${inusercd}.csv
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

# CSVのZIP作成
#rm -fr ${download}/${dir}/${dir}_${inusercd}.csv.zip
cd ${download}/${dir}
zip -mq ${download}/${dir}/${dir}_${inusercd}.csv.zip ${dir}_${inusercd}.csv #-mファイルの移動、元ファイルがなくなります。
outfile=${download}/${dir}/${dir}_${inusercd}.csv.zip
echo ${outfile}
#cat ${download}/${dir}/${dir}_${inusercd}.csv.zip
fi

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


# 終了
rm -rf ${tmp}-* &>/dev/null
exit 0
