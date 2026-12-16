#!/bin/bash -xv
#
# HANBAISRK_REG_INSERT.CGI >>> 販売奨励金料率新規登録
# Usage : HANBAISRK_REG_INSERT.CGI
#
# Author :linxue Date :20230802

# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial

#走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数チェック
[ $# -eq 7 ] || exit 1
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
#部門料率リスト
instmp=$7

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
#奨励金契約マスタのデータ挿入
cat <<FIN >${tmp}-insContractSql
INSERT INTO [account].[dbo].[Mst_Incentive_Contract]
           ([ContractCode]
           ,[SupplierCode]
           ,[AccountDate]
           ,[CalcStartDate]
           ,[CreatUser]
           ,[UpdateUser])
     VALUES
           (${contractCode}
           ,${supplierCode}
           ,case when '${accountDate}'='_' then null else '${accountDate}' end
           ,'${calcStartDate}'
           ,${userCode}
           ,${userCode})
FIN
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-insContractSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金契約マスタのデータ挿入に失敗しました。"

#最大管理ID取得
cat <<FIN >${tmp}-srchSql
select max(ManageID) from [account].[dbo].[Mst_Incentive_Contract] where [SupplierCode]='${supplierCode}'
FIN
jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
#管理ID
manageID=$(cat ${tmp}-result |selcol -c1)

#奨励金全般料率マスタのデータ挿入
if [ ${contractFee} != "_" ];then
   cat <<FIN >${tmp}-insGeneralSql
INSERT INTO [account].[dbo].[Mst_Incentive_General_Rate]
           ([ManageID]
           ,[ContractCode]
           ,[SupplierCode]
           ,[ContractFee])
     VALUES
           (${manageID}
           ,${contractCode}
           ,${supplierCode}
           ,convert(numeric(18,4),'${contractFee}')/100)
FIN
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-insGeneralSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金全般料率マスタのデータ挿入に失敗しました。"
fi

#奨励金部門料率マスタのデータ挿入
if [ $(awk '$1=="'_'"' ${instmp} |rowc) -eq 0 ];then
   cat ${instmp} |
   #1.部門CD 2.部門名 3.料率 4.計算区分
   while read departmentCD departmentName depFee calcType ;do
   echo "INSERT INTO account.dbo.Mst_Incentive_Department_Rate (ManageID,ContractCode,SupplierCode,CalcType,DepartmentCode,DepartmentName,DepFee) \
   VALUES (${manageID},${contractCode},${supplierCode},${calcType},${departmentCD},'${departmentName}'\
   ,case when '${depFee}'='0' then null else convert(numeric(18,4),'${depFee}')/100 end) ; "  >>${tmp}-insDeptSql
   #奨励金部門料率マスタのデータ挿入
   :;done
if [  -s ${tmp}-insDeptSql ];then
jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-insDeptSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金部門料率マスタのデータ挿入に失敗しました。"
fi
fi

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
rm -rf ${tmp}-*
exit 0
