#!/bin/bash -xv
#
# WEBGIS_TEST.CGI >>>web抽出テストCGI
# Usage : WEBGIS_TEST.CGI
#
# Written by TRE.zhangxing /Date : 14 Aug.2018
#
# http://10.2.7.67:9005/~trial/JIHA/CGI/APACHE_TEST.CGI?flg=0
#
#環境変数設定
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/AP/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

#変数定義
cgid=/home/trial/AP/JIHA/CGI
tmp=/tmp/$$-$(basename $0).$(date +%Y%m%d%H%M%S)

#ヘッダ出力
#echo "Content-type:text/xml;charset=UTF-8"
#echo "Content-Type:text/plain"
#echo

# SOAP処理
echo ${QUERY_STRING} |qsstr     >${tmp}-query

#dd bs=${CONTENT_LENGTH}	|
#qsstr -i_ -l_ 		> ${tmp}-data

#flg=$(readvalue -uflg ${tmp}-data)     #flg(0:名前 1:ダウンロードfile)
flg=$(readvalue -uflg ${tmp}-query)

# 引数処理
# 1.モード

if [ ${flg} == 0 ] ; then

    echo "Content-Type:text/plain"
    echo
    echo this is ${HOSTNAME}.$(date +%Y%m%d%H%M%S)

else

    echo this is ${HOSTNAME}.$(date +%Y%m%d%H%M%S) >${tmp}-apache_test.csv

    echo "Content-type:application/ms-Excel;charset=UTF-8"
    echo "Content-Disposition: attachment; filename=apache.csv; charset=UTF-8" | nkf -W8 -sxLw
    echo ""

    cat ${tmp}-apache_test.csv

fi
#一時ファイル削除
rm -r ${tmp}-* 2>/dev/null
exit 0
