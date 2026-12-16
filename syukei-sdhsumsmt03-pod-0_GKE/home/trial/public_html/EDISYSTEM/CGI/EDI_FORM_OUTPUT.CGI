#!/bin/bash -xv
#
# EDI_FORM_OUTPUT.CGI >>> 電子マネー・ビール券帳票作成
# Written by YUHAITENG /Date : 20171110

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

ERROR_EXIT(){
  touch ${logd}/$(basename $0).${HOSTNAME}.ERROR.${sday}
  echo "error"
  exit 1
}
# ヘッダ出力
echo "Content-type:application/octet-stream;"
echo ""

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

# パラメータ取得
money=$(readvalue -u "money" $tmp-param)
beer=$(readvalue -u "beer" $tmp-param)
gold=$(readvalue -u "gold" $tmp-param)
start_date=$(readvalue -u "start_date" $tmp-param)
end_date=$(readvalue -u "end_date" $tmp-param)
buy_date=$(readvalue -u "buy_date" $tmp-param)
business_date=$(readvalue -u "business_date" $tmp-param)

# 検索実行
shl=EDI_FORM_OUTPUT.SEARCH
${shld}/${shl} ${money} ${beer} ${gold} ${start_date} ${end_date} ${buy_date} ${business_date}>${tmp}-result
[ $? -eq 0 ] || ERROR_EXIT

# 結果表示
cat ${tmp}-result

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
