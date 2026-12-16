#!/bin/bash -xv
#
# EDI_YOTAKU_OUTPUT.CGI >>> 預託データ
# Written by lin.lefeng /Date : 20171108

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/AP/EDISYSTEM/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
shld=/home/trial/AP/EDISYSTEM/CGI

# ヘッダ出力
#echo "Content-type:text/xml;charset=UTF-8"
echo "Content-type:application/octet-stream;"
echo ""

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

# パラメータ取得
srchDlvDateFrom=$(readvalue -u "srchDlvDateFrom" $tmp-param)
srchDlvDateTo=$(readvalue -u "srchDlvDateTo" $tmp-param)
store=$(readvalue -u "store" $tmp-param)

# 検索実行
shl=EDI_YOTAKU_OUTPUT.SEARCH
${shld}/${shl} ${srchDlvDateFrom} ${srchDlvDateTo} ${store}>${tmp}-result
[ $? -eq 0 ] || ERROR_EXIT

# 結果表示
cat ${tmp}-result

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0

ERROR_EXIT(){
  touch ${semd}/$(basename $0).${HOSTNAME}.ERROR.${sday}
  echo "error"
  exit 1
}