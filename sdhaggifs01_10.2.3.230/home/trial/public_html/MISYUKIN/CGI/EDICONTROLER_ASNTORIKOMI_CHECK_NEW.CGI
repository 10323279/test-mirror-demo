#!/bin/bash -xv
#
# EDICONTROLER_ASNTORIKOMI_CHECK.CGI >> ASN取込ファイルチェック
# Usage : EDICONTROLER_ASNTORIKOMI_CHECK.CGI <YYYYMMDD>
#
# Written by lu.zejian /Date : 20170301
# Modified by zhangyunfeng 20230313 デッドロック問題対応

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
filePath=/SND/MNT/EDISHARE_ShipmentNEW
fileTo=/home/trial/AP/EDISYSTEM/DOWNLOAD/ASNFILE
server=10.2.3.94
user=manager
db=ASNNew
password=__REDACTED__
tb_in=TB_WK_ASNchkFile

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

#startDay=20170116
#endDay=20170116
#startTime=201701161703
#endTime=201701161704

#vendor=4851


# zhangyunfeng 20230310 デッドロック問題対応 edit begin
#if [ "${vendor}" -eq "0" ]; then
#  echo "select * from ASNNew.dbo.TB_WK_ASNchkFile with(nolock) where updatetime between "${startTime}" and "${endTime}>${tmp}-sqlscript
#else
#  echo "select * from ASNNew.dbo.TB_WK_ASNchkFile with(nolock) where updatetime between "${startTime}" and "${endTime}"AND CONVERT(INT,vendorCD)="${vendor}>${tmp}-sqlscript
#fi

cat <<FIN >${tmp}-sqlscript
SELECT left(TF.creatTime,12) AS updatetime
    ,TF.filename
    ,TF.vendorCD
    ,TF.vendorName
    ,TF.detailNum
    ,TF.dbNum
    ,ISNULL(TN.asnNum,TF.asnNum) AS asnNum
    ,TF.memo
    ,TF.filename_error
FROM ASNNew.dbo.TB_WK_ASNchkFile TF with(nolock)
LEFT JOIN ASNNew.dbo.TB_WK_ASNFile_InputNum TN with(nolock) 
ON TF.creatTime = TN.creatTime
AND TF.updatetime = TN.updatetime
AND TF.filename = TN.filename
AND TF.vendorCD = TN.vendorCD
FIN

if [ "${vendor}" -eq "0" ]; then
  echo " where left(TF.creatTime,12) between "${startTime}" and "${endTime}>>${tmp}-sqlscript
else
  echo " where left(TF.creatTime,12) between "${startTime}" and "${endTime}"AND CONVERT(INT,TF.vendorCD)="${vendor}>>${tmp}-sqlscript
fi
# zhangyunfeng 20230310 デッドロック問題対応 edit end

# 履歴データ取得

jd2s.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript > ${tmp}-tmpresult
[ $? -eq 0 ] || ERROR_EXIT

# echo "updatetime filename vendor vendorName detailNum dbNum asnNum errors" >${tmp}-dbresult
# 10097454 20180411 add 店铺21 error文件名
echo "updatetime filename vendor vendorName detailNum dbNum asnNum errors filename_error" >${tmp}-dbresult

cat ${tmp}-tmpresult |sort -r -k1 >>${tmp}-dbresult
[ $? -eq 0 ] || ERROR_EXIT

mkdir -p ${fileTo}

selcol -c1,2 ${tmp}-tmpresult                  |
ssort -k1,2                                    |
hejoin -v -k1,2 ${fileTo}/ASNFILE -            |                               
substr -c1.1.8                                 |
while read day file ; do
  mkdir -p ${fileTo}/${day}
  cp -p ${filePath}/${day}/${file} ${fileTo}/${day}/
:;done

selcol -c1,2 ${tmp}-tmpresult                  |
ssort -k1,2                             >${fileTo}/ASNFILE

cat ${tmp}-dbresult
[ $? -eq 0 ] || ERROR_EXIT

# 終了処理
rm -Rf ${tmp}-* &>/dev/null
exit 0
