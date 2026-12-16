#!/bin/bash -xv
#
# HANBAISRK_TORIKESHI.CGI >>> 販売奨励金料率予約取消
# Usage : HANBAISRK_TORIKESHI.CGI
#
# Author :linxue Date :20230802

# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial

#走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
shld=${HOME}/AP/MISYUKIN
sqld=${shld}/TBL/SQL
#サーバ
server=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c2)
#データベース
db=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c3)
#ユーザ
user=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c4)
#パス
pwd=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c5)

ERROR_EXIT(){
  echo '{"error":"1"}'
  exit 1
}

# ヘッダ出力
echo "Content-type:text/html;charset=UTF-8"
echo ""

# SOAP処理
dd count=$CONTENT_LENGTH bs=1                              |
qsstr -l_ -i_                                              >  ${tmp}-param
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

#適用日
srchDate=$(readvalue -usrchDate  ${tmp}-param)
[ -z ${srchDate} ] && ERROR_EXIT
#取引先CD
supplierCode=$(readvalue -usupplierCode  ${tmp}-param)
[ -z ${supplierCode} ] && ERROR_EXIT
#契約番号
contractCode=$(readvalue -ucontractCode  ${tmp}-param)    #店舗リスト
[ -z ${contractCode} ] && ERROR_EXIT
#管理ID
manageID=$(readvalue -umanageID  ${tmp}-param)    #店舗リスト
[ -z ${manageID} ] && ERROR_EXIT
#取消フラグ 0:有効 1:予約取消 2:削除
delFlag=$(readvalue -udelFlag  ${tmp}-param)    #店舗リスト
[ -z ${delFlag} ] && ERROR_EXIT
#更新者
userCode=$(readvalue -uuserCode  ${tmp}-param)    #店舗リスト
[ -z ${userCode} ] && ERROR_EXIT

#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
#取消語句
if [ ${delFlag} == "1" ];then
cat <<FIN >${tmp}-updSql
update [account].[dbo].[Mst_Incentive_Contract] 
  set [delFlag]=${delFlag}
  ,UpdateUser=${userCode}
  ,UpdateTime=getdate()
  where ContractCode='${contractCode}'
 AND SupplierCode='${supplierCode}'
AND ManageID='${manageID}'

  update [account].[dbo].[Mst_Incentive_Contract] 
  set CalcEndDate='2070-12-31'
  ,UpdateUser=${userCode}
  ,UpdateTime=getdate()
  where delFlag=0 
AND SupplierCode='${supplierCode}'
AND CalcEndDate=dateadd(day,-1,(select CalcStartDate from [account].[dbo].[Mst_Incentive_Contract] where ManageID='${manageID}') )
FIN
elif [ ${delFlag} == "2" ];then
cat <<FIN >${tmp}-updSql
update [account].[dbo].[Mst_Incentive_Contract] 
  set [CalcEndDate]='${srchDate}'
  ,UpdateUser=${userCode}
  ,UpdateTime=getdate()
  where ContractCode='${contractCode}'
 AND SupplierCode='${supplierCode}'
AND ManageID='${manageID}'
FIN
fi
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-updSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "予約取消に失敗しました。"
echo "0"
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


rm -rf ${tmp}-*
exit 0
