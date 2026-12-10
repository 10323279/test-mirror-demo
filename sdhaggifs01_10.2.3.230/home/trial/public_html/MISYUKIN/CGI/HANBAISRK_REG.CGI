#!/bin/bash -xv
#
# HANBAISRK_REG.CGI >>> 販売奨励金料率登録
# Usage : HANBAISRK_REG.CGI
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

#更新フラグ  1:新規登録 2:編集
updateFlag=$(readvalue -uupdateFlag  ${tmp}-param)
[ -z ${updateFlag} ] && ERROR_EXIT
#適用日
calcStartDate=$(readvalue -ucalcStartDate  ${tmp}-param)
[ -z ${calcStartDate} ] && ERROR_EXIT
#取引先CD
supplierCode=$(readvalue -usupplierCode  ${tmp}-param)
[ -z ${supplierCode} ] && ERROR_EXIT
#契約番号
contractCode=$(readvalue -ucontractCode  ${tmp}-param)    
[ -z ${contractCode} ] && ERROR_EXIT
#更新者
userCode=$(readvalue -uuserCode  ${tmp}-param)    
[ -z ${userCode} ] && ERROR_EXIT
#決済日
accountDate=$(readvalue -uaccountDate  ${tmp}-param)
#全般料率
contractFee=$(readvalue -ucontractFee  ${tmp}-param) 
#部門料率リスト
deptFeeList=$(readvalue -udeptFeeList  ${tmp}-param)
#管理ID
manageID=$(readvalue -umanageID  ${tmp}-param)

#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
#部門料率リストかいせき
if [ ${deptFeeList} != "_" ];then
echo ${deptFeeList} > ${tmp}-deptFeeList
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
fi
:>${tmp}-deptList
if [ -s ${tmp}-deptFeeList ];then
cat ${tmp}-deptFeeList               |
##1.部門CD 2.部門名 3.料率 4.計算区分
sed 's/ //g'                         |
#1.部門CD 2.部門名 3.料率 4.計算区分
sed 's/<@>/ /g'                      |
#1.部門CD 2.部門名 3.料率 4.計算区分
tov                                  |
#1.部門CD 2.部門名 3.料率 4.計算区分
sed 's/ //g'                         |
#1.部門CD 2.部門名 3.料率 4.計算区分
sed 's/,/ /g'                        |
#1.部門CD 2.部門名 3.料率 4.計算区分
sed '/^$/d'                          |
#1.部門CD 2.部門名 3.料率 4.計算区分
selcol -c1,4                         |
#1.部門CD 2.部門名 3.料率 4.計算区分
ssort -k1,4                          |
#1.部門CD 2.部門名 3.料率 4.計算区分
lstrow -k1,4                         > ${tmp}-deptList
#1.部門CD 2.部門名 3.料率 4.計算区分
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
fi
#新規登録
if [ ${updateFlag} == "1" ];then
#取引先存在判断語句
cat <<FIN >${tmp}-srchSql
SELECT  *
  FROM [account].[dbo].[Mst_Incentive_Contract]  
 WHERE SupplierCode='${supplierCode}'
 and delFlag=0
 and CalcEndDate>='${calcStartDate}'
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#取引先存在判断
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
#データが存在し、メッセージを返す
if [  -s ${tmp}-result ];then
    echo '{"error":"指定取引先が既に存在しているので既存契約の編集を行ってください。"}'

    rm -rf ${tmp}-*
    exit 0
fi
#データが存在しない、新規登録
${shld}/CGI/HANBAISRK_REG_INSERT.CGI ${calcStartDate} ${supplierCode} ${contractCode} ${accountDate} ${contractFee} ${userCode} ${tmp}-deptList 
[ $? -eq 0 ] || ERROR_EXIT
#編集
elif [ ${updateFlag} == "2" ];then
#編集データリスト判断語句
cat <<FIN >${tmp}-srchSql
SELECT  *
  FROM [account].[dbo].[Mst_Incentive_Contract]  
 WHERE ManageID='${manageID}'
 and SupplierCode='${supplierCode}'
 and CalcStartDate='${calcStartDate}'
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
if [  -s ${tmp}-result ];then
#編集データ存在、適用日は同じ、更新データ 
${shld}/CGI/HANBAISRK_REG_UPDATE.CGI ${calcStartDate} ${supplierCode} ${contractCode} ${accountDate} ${contractFee} ${userCode} ${manageID} ${tmp}-deptList 
[ $? -eq 0 ] || ERROR_EXIT

else
#編集データ存在、適用日が異なる、更新終了日
cat <<FIN >${tmp}-updContractSql
      update [account].[dbo].[Mst_Incentive_Contract] 
      set CalcEndDate=dateadd(day,-1,'${calcStartDate}')
         ,UpdateTime=GETDATE()
         ,UpdateUser='${userCode}'
       WHERE delflag=0
       and SupplierCode='${supplierCode}'
       and CalcEndDate='2070-12-31'

FIN

jrun.jar -s${server}:${db}:${user}:${pwd} -q${tmp}-updContractSql  &> /dev/null
#更新文実行
[ $? -eq 0 ] || ERROR_EXIT "奨励金契約マスタのデータ挿入に更新しました。"
#新規登録
${shld}/CGI/HANBAISRK_REG_INSERT.CGI ${calcStartDate} ${supplierCode} ${contractCode} ${accountDate} ${contractFee} ${userCode} ${tmp}-deptList
[ $? -eq 0 ] || ERROR_EXIT
 fi
fi

echo "0"
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
rm -rf ${tmp}-*
exit 0
