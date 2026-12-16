#!/bin/bash -xv
#
# EDICONTROLER_ASNTORIKOMI_CHECK.CGI >> ASN取込ファイルチェック
# Usage : EDICONTROLER_ASNTORIKOMI_CHECK.CGI <YYYYMMDD>
#
# Written by lu.zejian /Date : 20170301
# Modified by luhuabin 20180308 BHR,BMR,BSR特殊対応
# Modified by shasha 20200324 負荷問題対応

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial
logd=${HOME}/AP/MISYUKIN/LOG                     # ログディレクトリ
# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
            
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
sday=$(date +%Y%m%d)                             # 日付
filePath=/SND/MNT/EDISHARE                       # 処理したファイルパス
server=10.2.3.94
db=ASN       
user=manager
password=__REDACTED__
# shasha 20200324 負荷問題対応　del
# tb_in=tmp_ASNchkFile
    
# ヘッダ出力 
echo "Content-type:text/xml;charset=UTF-8"
echo ""
    
# エラー時の終了処理定義
ERROR_EXIT(){ 
  if [ $# -gt 0 ]; then 
     echo "error: get file $1 failed"
  fi
  exit 1
}

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT



# パラメータ取得
startDay=$(readvalue -u "startDay" $tmp-param)
endDay=$(readvalue -u "endDay" $tmp-param)
startTime=$(readvalue -u "startTime" $tmp-param)
endTime=$(readvalue -u "endTime" $tmp-param)
vendor=$(readvalue -u "srhVendor" $tmp-param)
# shasha 20200324 負荷問題対応　del　start
# user_id=$(readvalue -u "srhUser" $tmp-param)
# errorFlag=$(readvalue -u "errorFlag" $tmp-param)
# shasha 20200324 負荷問題対応　del　end

# startDay=20200218
# endDay=20200218
# startTime=202002180000
# endTime=202002182400
# vendor=0
# user_id=45870
# errorFlag=0


# shasha 20200324 負荷問題対応　add　start
if [ "${vendor}" -eq "0" ]; then
  echo "select * from ASN.dbo.TB_WK_ASNchkFile with(nolock) where updatetime between "${startTime}" and "${endTime}>${tmp}-sqlscript
else
  echo "select * from ASN.dbo.TB_WK_ASNchkFile with(nolock) where updatetime between "${startTime}" and "${endTime}"AND CONVERT(INT,vendorCD)="${vendor}>${tmp}-sqlscript
fi

# 履歴データ取得

jd2s.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript > ${tmp}-tmpresult
[ $? -eq 0 ] || ERROR_EXIT


echo "updatetime filename vendor vendorName detailNum dbNum asnNum errors filename_error" >${tmp}-dbresult

cat ${tmp}-tmpresult |sort -r -k1 >>${tmp}-dbresult
[ $? -eq 0 ] || ERROR_EXIT

cat ${tmp}-dbresult
[ $? -eq 0 ] || ERROR_EXIT
# shasha 20200324 負荷問題対応　add　end

# shasha 20200324 負荷問題対応　del　start
# #共配ベンダー
# cat << EOF >${tmp}-vendors
# 000495 000495
# 000495 001254
# EOF

#shasha 20200324 負荷問題対応　　start
# # 日付ファイル取得
# sdate -e ${startDay} ${endDay} | tov >$tmp-date

# # ファイルデータ取得
# cat ${tmp}-date |
# # ${tmp}-dbdate
# # 1.受信日時 2.ファイル名 3.vendor_code 4.ファイルに明細数 5.伝票番号 6.店舗コード 7.部門コード 8.発注日 9.納品日
# while read srcdate; do
#   if [ "${vendor}" -eq "0" ]; then
#     find ${filePath} -path ${filePath}/BMSTEST -prune -o -type f -name "Cpasn*${srcdate}*" >${tmp}-path-$srcdate
#   else
#     vendor=000000${vendor}
#     vendor=${vendor:0-6}
#     awk '$1=='"${vendor}"'{print $2}' ${tmp}-vendors >${tmp}-vendor
#     if [ -s ${tmp}-vendor ]; then
#       cat  ${tmp}-vendor  |
#       while read vendor; do
#         find ${filePath} -path ${filePath}/BMSTEST -prune -o -type f -name "Cpasn*${vendor}_${srcdate}*" >>${tmp}-path-$srcdate
#       : ; done
#     else
#       find ${filePath} -path ${filePath}/BMSTEST -prune -o -type f -name "Cpasn*${vendor}_${srcdate}*" >${tmp}-path-$srcdate
#     fi
#   fi


#  if [ -s ${tmp}-path-$srcdate ]; then
#   cat ${tmp}-path-$srcdate |
#   #xargs cat               |
#   while read file1; do
#    #detailNum=$(grep -o BMR $file1|wc -l)                    #ファイルの明細数
#    detailNum=$(grep -o -E 'BMR[0-9]{13}' $file1|wc -l)                    #ファイルの明細数
#    fileName=$(echo $file1 | cln -d/| tov | tail -n1)        #ファイル名
#    fileTime=$(echo $fileName | cln -d_| tov | tail -n1 | substr -c1.1.12)    #受信日時
#    vendors=$(echo $fileName | cln -d_| tov | head -n1 | substr -c1.6.6)
#    if [ ${fileTime} -ge ${startTime} ] && [ ${fileTime} -le ${endTime} ];then
#     nkf -wxLu $file1        |
#     sed 's/ /_/g'           |
#     tr -s [:space:]         |
#     sed 's/ //g'            |
#     #sed 's/BHR/\n/g'        |
#     sed 's/BHR\([0-9]\{13\}\)/\n\1/g'              |
#     sed /^$/d               |
#     selcol -c1 -c1 -c1 -c1 -c1                     |
#     substr -c1.1.8          |
#     substr -c2.16.6         |
#     substr -c3.22.4         |
#     substr -c4.28.6         |
#     substr -c5.34.6         |
#     sed 's/_//g'            |
#     awk '{print '$fileTime',"'${fileName}'","'${vendors}'",'$detailNum',$1,$2,$3,$4,$5,'$user_id'}'>> ${tmp}-data
#   fi
#   done
#  fi
# done

# #cat ${tmp}-file2 | fstrow -k1 >${tmp}-file3
# #cat ${tmp}-file2 | lstrow -k1 >>${tmp}-file3

# # 履歴データ取得
# echo "select * from ASN.dbo.TB_WK_ASNchkFile where updatetime between "${startTime}" and "${endTime}>${tmp}-sqlscript
# jrun.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript > ${tmp}-dbhistory
# [ $? -eq 0 ] || ERROR_EXIT

# cat ${tmp}-data | hejoin -v -k1,2 ${tmp}-dbhistory >${tmp}-inDB

# #ヘッダーと履歴取得


# cat ${tmp}-dbhistory                      |
# hejoin -k1,2 <(kuniq -k1,2 ${tmp}-data)   |
# awk '{print $1,$2,$3,$4,$5,$6,$7,"NULL"}' >${tmp}-tmpresult

# echo "delete from ASN.dbo.tmp_ASNchkFile where user_id="${user_id}>${tmp}-sqlscript


# # 以前の対象ベンダーを削除します
# jrun.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript &> /dev/null
# [ $? -eq 0 ] || ERROR_EXIT
# # ファイルデータDBに取込
# #java -jar /home/SMART_TRIAL/jdfs.jar -s${server}:${db}:${tb_in}:${user}:${password} -f${tmp}-dbdate &> /dev/null
# dbset -C EDICONTROLER -d ${db} -t ${tb_in} ${tmp}-inDB &> /dev/null

# [ $? -eq 0 ] || ERROR_EXIT
# # DB明細数取得
# echo "EXEC UP_ASN_Select_FileCheck "${user_id}","${errorFlag}>${tmp}-sqlscript
# jd2s.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript >>${tmp}-tmpresult
# [ $? -eq 0 ] || ERROR_EXIT

# echo "updatetime filename vendor vendorName detailNum delnoteno dbNum errors" >${tmp}-dbresult

# cat ${tmp}-tmpresult |ssort -k1 >>${tmp}-dbresult

# cat ${tmp}-dbresult
# shasha 20200324 負荷問題対応　del　end


# 終了処理
#rm -Rf ${tmp}-* &>/dev/null
exit 0
