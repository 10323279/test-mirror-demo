#!/bin/bash -xv
#
# HANBAISRK_SYOUSAI_KENSAKU.CGI >>> 販売奨励金料率詳細検索
# Usage : HANBAISRK_SYOUSAI_KENSAKU.CGI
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
[ -z ${supplierCode} ] && ERROR_EXIT
#契約番号
contractCode=$(readvalue -ucontractCode  ${tmp}-param)    #店舗リスト
[ -z ${contractCode} ] && ERROR_EXIT
#更新者
manageID=$(readvalue -umanageID  ${tmp}-param)    #店舗リスト
[ -z ${manageID} ] && ERROR_EXIT


#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
#奨励金全般料率情報の取得
cat <<FIN >${tmp}-srchSql
SELECT  mic.ManageID,mic.[SupplierCode]
      ,su.SupplierName
      ,mic.[ContractCode]
      ,mic.CalcStartDate
      ,case when mic.AccountDate='' then null else mic.AccountDate end as AccountDate 
      ,gr.ContractFee*100 as ContractFee
  FROM [account].[dbo].[Mst_Incentive_Contract] mic
  inner join [MasterDB].[dbo].[Suppliers] su
  on mic.SupplierCode=su.SupplierCD 
 left join [dbo].[Mst_Incentive_General_Rate] gr
 on mic.ManageID=gr.ManageID
 and mic.ContractCode=gr.ContractCode
 and mic.SupplierCode=gr.SupplierCode 
WHERE mic.ContractCode='${contractCode}'
 AND mic.SupplierCode='${supplierCode}'
 AND mic.CalcStartDate='${srchDate}'
 AND mic.ManageID='${manageID}'

FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"

if [ ! -s ${tmp}-result ];then
    echo "[{\"projectList\":[]}]"

    rm -rf ${tmp}-*
    exit 0
fi
#奨励金部門料率情報の取得
cat <<FIN >${tmp}-srchDeptSql
SELECT de.DepartmentCode
      ,de.DepartmentName
      ,de.DepFee*100 as DepFee
      ,de.CalcType
  FROM [account].[dbo].[Mst_Incentive_Department_Rate] de
  where de.ContractCode='${contractCode}'
     AND de.SupplierCode='${supplierCode}'
     AND de.ManageID='${manageID}'

FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchDeptSql >${tmp}-depResult 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
  if [ ! -s ${tmp}-result ];then
    echo "\"depFeeList\":[]" >${tmp}-depList
  else
    cat - ${tmp}-depResult                                          |
     # 1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分 
    awk '{print sprintf("%s %s %s %s",$1,$2,$3,$4)}'                |
     # 1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分 
    render -i -lPROJECTJSON ${tbld}/hanbaisrk_dept_json_model       |
    toh -l','                                                             >${tmp}-depFeeList                                                         
    # 1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分 
    #部門リストJSON処理
    echo "\"depFeeList\":["                                         |
    cat - ${tmp}-depFeeList                                         |
    cat - <(echo "],")                                               >${tmp}-depList 
  fi
#部門リストJSON
depList=$(cat ${tmp}-depList)

#結果を返す
echo "[{"${depList}""
#部門リストJSON
cat ${tmp}-result                                                    |
# 1.管理ID 2.取引先CD 3.取引先名 4.契約番号 5.適用日 6.決済日 7.全般料率
awk '{print sprintf("%s %s %s %s %s %s %s ",$1,$2,$3,$4,$5,$6=="_"?"":$6,$7)}'  |
# 1.管理ID 2.取引先CD 3.取引先名 4.契約番号 5.適用日 6.決済日 7.全般料率 
render -i -lPROJECTJSON ${tbld}/hanbaisrk_syousai_json_model    
                                                
# 1.管理ID 2.取引先CD 3.取引先名 4.契約番号 5.適用日 6.決済日 7.全般料率 
echo "}]"

#///////////////////////////////////////////////////////////////////////////////////////////////
rm -rf ${tmp}-*
exit 0

