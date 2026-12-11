#!/bin/bash -xv
#
# HANBAISRK_EXCEL_KENSAKU.CGI >>> 販売奨励金料率一覧EXCEL出力
# Usage : HANBAISRK_EXCEL_KENSAKU.CGI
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
tbld=${shld}/TBL
sqld=${shld}/TBL/SQL

server=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c2)
db=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c3)
user=$(cat ${sqld}/HANBAISRK_KENSAKU_DB|awk '$1=="HANBAISRK"'|selcol -c4)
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
#srchDate=2023-01-01
#allHistFlag=false
srchDate=$(readvalue -usrchDate  ${tmp}-param)
[ -z ${srchDate} ] && ERROR_EXIT
supplierCode=$(readvalue -usupplierCode  ${tmp}-param)
#[ -z ${supplierCode} ] && ERROR_EXIT
contractCode=$(readvalue -ucontractCode  ${tmp}-param)    #店舗リスト
departmentCode=$(readvalue -udepartmentCode  ${tmp}-param)


#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
cat <<FIN >${tmp}-srchSql
DECLARE @SQL VARCHAR(MAX)
SET @SQL='
SELECT  2 AS updateFlag
     ,mic.[SupplierCode]
      ,su.SupplierName
     ,mic.[ContractCode]
      ,mic.AccountDate
      ,gr.ContractFee*100 as ContractFee
      ,de.DepartmentCode
      ,de.DepartmentName
      ,de.DepFee*100 as DepFee
      ,de.CalcType
  FROM [account].[dbo].[Mst_Incentive_Contract] mic
  left join [MasterDB].[dbo].[Suppliers] su
  on mic.SupplierCode=su.SupplierCD 
left join [dbo].[Mst_Incentive_Department_Rate] de
 on mic.ContractCode=de.ContractCode
 and mic.SupplierCode=de.SupplierCode
 and mic.manageID=de.manageID
 left join [dbo].[Mst_Incentive_General_Rate] gr
 on mic.ContractCode=gr.ContractCode
 and mic.SupplierCode=gr.SupplierCode
 and mic.manageID=gr.manageID
  where mic.delflag=0
    and  CalcStartDate<=''${srchDate}'' and CalcEndDate>=''${srchDate}'''
 
IF '${supplierCode}' is not null and '${supplierCode}' <>'' and '${supplierCode}' <>'_'
BEGIN
SET @SQL=@SQL+'
and mic.SupplierCode=''${supplierCode}'''
END

IF '${contractCode}' is not null and '${contractCode}' <>'' and '${contractCode}' <>'_'
BEGIN
SET @SQL=@SQL+'
and mic.ContractCode=''${contractCode}'''
END

IF '${departmentCode}' is not null and '${departmentCode}' <>'' and '${departmentCode}' <>'_'
BEGIN
SET @SQL=@SQL+'
and de.DepartmentCode=''${departmentCode}'''
END

print (@SQL)
EXECUTE (@SQL)

FIN
jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"

if [ ! -s ${tmp}-result ];then
    echo "[{\"projectList\":[]}]"

    rm -rf ${tmp}-*
    exit 0
fi


echo "[{\"projectList\":["
cat ${tmp}-result                                          |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 6.全般料率 7.部門CD 
#8.部門名 9.部門料率 10.部門契約計算区分
awk '{print sprintf("%s %s %s %s %s %s %s %s %s %s",$1,$2,$3,$4,$5,$6,$7,$8,$9,$10)}'  |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 6.全般料率 7.部門CD 
#8.部門名 9.部門料率 10.部門契約計算区分 
render -i -lPROJECTJSON ${tbld}/hanbaisrk_excel_json_model    |
toh -l","
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 6.全般料率 7.部門CD 
#8.部門名 9.部門料率 10.部門契約計算区分
echo "]}"
echo "]"

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////

rm -rf ${tmp}-*
exit 0

