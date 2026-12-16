#!/bin/bash -xv
#
# EDICONTROLER_PAYVENDOR_DELIVERY.CGI >> 支払ベンダー確認
# Usage : EDICONTROLER_PAYVENDOR_DELIVERY.CGI
#
# Written by Lu.zejian /Date : 20170207
# Updated by Tang.Jun /Date : 20171212

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

#走行ログの記録 20171212 tangjun add
logd=/home/trial/AP/MISYUKIN/LOG
echo "${logd}/LOG.$(basename $0).$(date +%Y%m%d).$(date +%H%M%S)_$$" &>/dev/null
exec 2>${logd}/LOG.$(basename $0).$(date +%Y%m%d).$(date +%H%M%S)_$$

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8


# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
server=10.2.3.94
db=PurchaseOnAccount
user=manager
pawd=manage
tbl_in=TrVendor
insday=$(date +%Y%m%d)
yday=$(sdate yesterday)  # 20171212 tangjun add

# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || echo "error"

# 20171212 tangjun update begin
#echo "delete from PurchaseOnAccount.dbo.TrVendor where insday<>"$insday>$tmp-sqlscript
echo "insert into PurchaseOnAccount.dbo.TrVendorHistory select *, getDate() from PurchaseOnAccount.dbo.TrVendor where insday<"$yday>$tmp-sqlscriptbk
echo "delete from PurchaseOnAccount.dbo.TrVendor where insday<"$yday>$tmp-sqlscript
# 20171212 tangjun update end


# 以前の対象ベンダーをコピーします
jrun.jar -s${server}:${db}:${user}:${pawd} -q${tmp}-sqlscriptbk

# 以前の対象ベンダーを削除します
jrun.jar -s${server}:${db}:${user}:${pawd} -q${tmp}-sqlscript

# パラメータ取得
vendor=$(readvalue -u "srhVendor" $tmp-param)
#payDay=$(readvalue -u "srhPayDay" $tmp-param)

# 今回の対象ベンダーをテーブルに転送します 20171212 tangjun update
#echo ${vendor}|cln -d,|tov|awk '{print $1,'$payDay','$insday'}' >$tmp-data
echo ${vendor} |cln -d,|tov -n2|awk '{print $1,$2,'$insday'}' >$tmp-data

# 20171212 tangjun update
#dbset -C EDICONTROLER -d ${db} -t ${tbl_in} ${tmp}-data
java -jar /home/SMART_TRIAL/jdfs.jar -s${server}:${db}:${tbl_in}:${user}:${pawd} -f${tmp}-data &> /dev/null

[ $? -ne 0 ] && exit 1   # 20171212 tangjun add
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
