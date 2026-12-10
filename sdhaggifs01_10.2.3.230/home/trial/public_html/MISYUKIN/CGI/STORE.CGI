#!/bin/bash -xv
#
# BUTURYUHI_CALCMEISAISYOKAI.SEARCH >> 月次物流FEE計算明細
# Usage : BUTURYUHI_CALCMEISAISYOKAI.SEARCH <YYYYMMDD>
#
# Written by Pei.renjie /Date : 20151130
# Modified by Liu.meijun /Date : 20161201  センターの追加

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/AP/MISYUKIN/LOG

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
shld=/home/trial/AP/MISYUKIN/CGI

# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

# パラメータ取得
storeIP=$(readvalue -u "ip" $tmp-param)

# 20161201 ADD end
# 検索実行
# 20161201 MOD start
#${shld}/${shl} ${vendor} ${accdate} >${tmp}-result
dbget -S "SELECT TOP 1 Storecd from dbo.mst_StoreIP WHERE STOREIP='"${storeIP}"' " -C "T-ORDER-MSV" -d sql_live > ${tmp}-result
# 20161201 MOD end

# 結果表示
cat ${tmp}-result

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
