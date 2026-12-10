#!/bin/bash -xv
# PROMOTION_DOWNLOAD.CGI >>> PROMOTIONダウンロード用の共通CGI
# 2200462 , 20131128
# Usage : PROMOTION_DOWNLOAD.CGI <dir> <filename>
# データ
# filename: 00022462.CSV.zip
# 機能説明
# 　　画面から直接保存したファイルをダウンロードする
#     http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_DOWNLOAD.CGI?dir=VOLUMESETBYSTORE&name=VOLUMESETBYSTORE_10120242.csv.zip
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
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:/${PATH}
export LANG=ja_JP.UTF-8

source /home/trial/.bashrc
export HOME=/home/trial
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
download=/home/trial/APDATA/PROMOTION_DOWNLOAD
jobcon=${SMART_JOBCON}
tbld=/${jobcon}/TBL

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
#QUERY_STRING="dir=SALESRECOVER&filename=.CSV"

echo ${QUERY_STRING} |qsstr     >${tmp}-query

dir=$(readvalue -udir ${tmp}-query)             #ファイルの直前のディレクトリ
name=$(readvalue -uname ${tmp}-query)       #ファイル名前

# ヘッダ出力
echo "Content-Disposition: attachment;charset=shif-jis; filename="$name
#echo "Content-Disposition: attachment;"
echo ""

cat ${download}/${dir}/$name
#cat /home/trial/AP/JIHAAI/DOWNLOAD/aaaaa.csv.zip

#/会社外部のメーカーのダウンロードのため------20201214--10004415Shaojiancheng--start
#//CSVのZIPをWEBサーバへ転送
#WEB SV からデータコピーする
svflg=${SMART_SVFLG}
#//ファイルチェック
cat << FIN | awk '$1!~/^#/{print $1}'|chkexists
${tbld}/JIHA.PROMOTION_SVIP SV管理LIST
FIN
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH
#SV判断IP決める
#"開発機""検証機""本番機"の分類名
svip1=$(awk '$1!~/^#/&&$2=="'${svflg}'"&&$3=="1"{print $1}' ${tbld}/JIHA.PROMOTION_SVIP)
svip2=$(awk '$1!~/^#/&&$2=="'${svflg}'"&&$3=="2"{print $1}' ${tbld}/JIHA.PROMOTION_SVIP)
ssh creat@${svip1} mkdir -p /opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/ </dev/null
ssh creat@${svip2} mkdir -p /opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/ </dev/null
ssh creat@${svip1} rm -fr /opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/$name </dev/null
ssh creat@${svip2} rm -fr /opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/$name </dev/null
scp ${download}/${dir}/$name creat@${svip1}:/opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/ </dev/null
scp ${download}/${dir}/$name creat@${svip2}:/opt/apache-tomcat-9.0.16/webapps/PromotionInput/downloadtmp/ </dev/null
#/会社外部のメーカーのダウンロードのため------20201214--10004415Shaojiancheng--end

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


# 終了
rm -rf ${tmp}-* &>/dev/null
exit 0
