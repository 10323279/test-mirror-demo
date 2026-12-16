#!/bin/bash -xv
#
# HANBAISRK_KENSAKU.CGI >>> 販売奨励金料率一覧検索
# Usage : HANBAISRK_KENSAKU.CGI
#
# Author :linxue Date :20230801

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
#全履歴検索フラグ
allHistFlag=$(readvalue -uallHistFlag  ${tmp}-param)    #店舗リスト
[ -z ${allHistFlag} ] && ERROR_EXIT
#ページ番号
startRecord=$(readvalue -ustartRecord  ${tmp}-param)    #店舗リスト
[ -z ${startRecord} ] && ERROR_EXIT
#1ページあたりの表示数
pageSize=$(readvalue -upageSize  ${tmp}-param)    #店舗リスト
[ -z ${pageSize} ] && ERROR_EXIT

startRow=$(echo ${startRecord} |scalc '$1+1')
endRow=$(echo ${startRecord} ${pageSize}|scalc '$1+$2')
#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
cat <<FIN >${tmp}-srchSql
DECLARE @SQL VARCHAR(MAX)
SET @SQL='
SELECT mic.ManageID,mic.[ContractCode] as ContractCode
      ,mic.[SupplierCode] as SupplierCode
	  ,su.SupplierName as SupplierName
      ,me.EmployeeName as UpdateUser
      ,CONVERT(VARCHAR(19), isnull(mic.UpdateTime,mic.CreatTime), 111) as UpdateTime
      ,CONVERT(VARCHAR(19), mic.[CalcStartDate], 111) as CalcStartDate
      ,CONVERT(VARCHAR(19), mic.[CalcEndDate], 111) as [CalcEndDate]
      ,ROW_NUMBER() OVER(ORDER BY mic.SupplierCode,mic.CalcStartDate) row_num
  FROM [account].[dbo].[Mst_Incentive_Contract] mic
  left join [MasterDB].[dbo].[Suppliers] su
  on mic.SupplierCode=su.SupplierCD
  left join [dbEmployee].[dbo].[mstEmployeeBasic] me
  on me.EmployeeCode=isnull(mic.UpdateUser,mic.CreatUser)
  where mic.delFlag=0'  
  IF '${allHistFlag}'='true'
    BEGIN
    SET @SQL=@SQL+'
    and (CalcStartDate>=''${srchDate}''
    or CalcEndDate>=''${srchDate}'')'
    END
    else
  BEGIN
    SET @SQL=@SQL+'
    and CalcStartDate<=''${srchDate}'' and CalcEndDate>=''${srchDate}'''
    END
  
IF '${supplierCode}' is not null and '${supplierCode}' <>'' and '${supplierCode}' <>'_'
BEGIN
SET @SQL=@SQL+'
and SupplierCode=''${supplierCode}'''
END
SET @SQL=@SQL+'
 order by mic.SupplierCode,mic.CalcStartDate' 
print (@SQL)
EXECUTE (@SQL)

FIN
jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"

if [ ! -s ${tmp}-result ];then
    echo "[{\"total_record\":0,\"page_num\":0,\"projectList\":[]}]"

    rm -rf ${tmp}-*
    exit 0
fi

totalRecord=$(rowc ${tmp}-result)
pageNum=$(echo ${totalRecord} ${pageSize} |scalc '$1/$2' |round -tB -c1.0)
echo "[{\"total_record\":${totalRecord},\"page_num\":${pageNum},\"projectList\":["
cat ${tmp}-result                                          |
# 1.管理ID 2.契約番号 3.取引先CD 4.取引先 5.更新者 6.更新日 7.適用開始日 8.適用終了日 9.rowNum 
awk '($9>='${startRow}' && $9<='${endRow}') {print sprintf("%s %s %s %s %s %s %s %s",$1,$2,$3,$4=="_"?"":$4,$5=="_"?"":$5,$6,$7,$8)}'  |
# 1.管理ID 2.契約番号 3.取引先CD 4.取引先 5.更新者 6.更新日 7.適用開始日 8.適用終了日 
render -i -lPROJECTJSON ${tbld}/hanbaisrk_json_model    |
toh -l","
# 1.管理ID 2.契約番号 3.取引先CD 4.取引先 5.更新者 6.更新日 7.適用開始日 8.適用終了日
echo "]}"
echo "]"

#///////////////////////////////////////////////////////////////////////////////////////////////
rm -rf ${tmp}-*
exit 0
