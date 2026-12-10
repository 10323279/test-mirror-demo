#!/bin/bash -xv
#
# HANBAISRK_REG_UPDATE.CGI >>> 販売奨励金料率編集
# Usage : HANBAISRK_REG_UPDATE.CGI
#
# Author :linxue Date :20230807

# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial

#走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数チェック
[ $# -eq 8 ] || exit 1
#適用日
calcStartDate=$1
#取引先CD
supplierCode=$2
#契約番号
contractCode=$3
#決済日
accountDate=$4
#全般料率
contractFee=$5
#更新者
userCode=$6
#管理ID
manageID=$7
#部門料率リスト
updtmp=$8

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
  exit 1
}


#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
if [ ${accountDate} == "_" ];then
   accountDate=null
fi
 cat <<FIN >${tmp}-updContractSql
      update [account].[dbo].[Mst_Incentive_Contract] 
      set AccountDate='${accountDate}'
         ,ContractCode='${contractCode}'
         ,UpdateTime=GETDATE()
         ,UpdateUser='${userCode}'
       WHERE ManageID='${manageID}'
       and SupplierCode='${supplierCode}'
       and CalcStartDate='${calcStartDate}'
       
      if((select count(1) from [account].[dbo].[Mst_Incentive_General_Rate] where ManageID='${manageID}' and SupplierCode='${supplierCode}' )>0)
BEGIN 
  update [account].[dbo].[Mst_Incentive_General_Rate] 
       set ContractFee=case when '${contractFee}'='_' then null else  convert(numeric(18,4),'${contractFee}')/100 end
           ,ContractCode='${contractCode}'
       WHERE ManageID='${manageID}'
       and SupplierCode='${supplierCode}'
end
else
BEGIN
INSERT INTO [account].[dbo].[Mst_Incentive_General_Rate]
           ([ManageID]
           ,[ContractCode]
           ,[SupplierCode]
           ,[ContractFee])
     VALUES
           ('${manageID}'
           ,'${contractCode}'
           ,'${supplierCode}'
           ,case when '${contractFee}'='_' then null else  convert(numeric(18,4),'${contractFee}')/100 end )
  end

FIN
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-updContractSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金契約マスタのデータ挿入に更新しました。"

echo "delete from [account].[dbo].[Mst_Incentive_Department_Rate] where ManageID='${manageID}' and SupplierCode='${supplierCode}' ;"  >>${tmp}-updDeptSql 
if [ $(awk '$1=="'_'"' ${updtmp} |rowc) -eq 0 ];then
   cat ${updtmp} |
   #1.部門CD 2.部門名 3.料率 4.計算区分
   while read departmentCD departmentName depFee calcType ;do
   echo "INSERT INTO account.dbo.Mst_Incentive_Department_Rate (ManageID,ContractCode,SupplierCode,CalcType,DepartmentCode,DepartmentName,DepFee) \
   VALUES (${manageID},${contractCode},${supplierCode},${calcType},${departmentCD},'${departmentName}'\
   ,case when '${depFee}'='0' then null else convert(numeric(18,4),'${depFee}')/100 end); "  >>${tmp}-updDeptSql
   #奨励金部門料率マスタのデータ更新
   :;done
[ $? -eq 0 ] || ERROR_EXIT 
fi
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-updDeptSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金部門料率マスタのデータ更新に失敗しました。"

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


rm -rf ${tmp}-*
exit 0
