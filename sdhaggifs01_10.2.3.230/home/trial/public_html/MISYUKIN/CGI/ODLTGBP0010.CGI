#!/bin/bash -xv
#
# ODLTGBP0010.CGI >> 横持マスタ単品メンテ一覧CSV出力
# Usage : ODLTGBP0010.CGI <YYYYMMDD>
#
# Written by wang.hao /Date : 20200224


#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

logd=/home/trial/public_html/MISYUKIN/LOG                    # ログディレクトリ
# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
            
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
sday=$(date +%Y%m%d)                             # 日付

server=10.2.3.94
db=OrderDB
user=manager
password=__REDACTED__
tbld=/home/trial/public_html/MISYUKIN

# ヘッダ出力 
echo "Content-type:application/octet-stream;charset=UTF-8"
echo ""
    
# エラー時の終了処理定義
ERROR_EXIT(){ 
  if [ $# -gt 0 ]; then 
     echo "error: get file $1 failed"
  fi
  exit 1
}

sql="SELECT
    t.BranchCD branchCD,
    t.ShipWarehouseCD shipWarehouseCD, 
    t.GrossWarehouseCD grossWarehouseCD,
    RTRIM(t.ProductCD) productCD
  FROM OrderDB.dbo.Lmst_TransferGrossBranchesProduct t"


# DB明細数取得
echo ${sql}    >${tmp}-sqlscript

jd2s.jar -s${server}:${db}:${user}:${password} -q${tmp}-sqlscript >>${tmp}-tmpresult
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT "失敗"


echo "[{\"posgres\":["
cat ${tmp}-tmpresult   |
render -i -lOBJMASTERJSON ${tbld}/CGI/objectmaster_json_model    |
toh -l","
echo "]}]"

# 終了処理
rm -Rf ${tmp}-* &>/dev/null
exit 0
