#!/bin/bash -xv
#
# HANBAISRK_TORIKOMI_INSERT.CGI >>> 販売奨励金料率取込登録
# Usage : HANBAISRK_TORIKOMI_INSERT.CGI
#
# Author :linxue Date :20230809

# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial

#走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数チェック
[ $# -eq 3 ] || exit 1
calcStartDate=$1
userCode=$2
tmp=$3


# 変数定義
#tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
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
#新規データリスト
cat ${tmp}-updDataList                    |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
awk '($2=='1' ) {print $0}'               |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
selcol -c3 -c5,11                         >>${tmp}-insList
#1.取引先CD  2.契約番号 3.決済日 4.全般料率 
#5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分  
[ $? -eq 0 ] || ERROR_EXIT 

#編集データリスト
cat ${tmp}-updDataList                    |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
awk '($2=='2' ) {print $0}'               |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
selcol -c3 -c5,11                         >${tmp}-updList
#1.取引先CD  2.契約番号 3.決済日 4.全般料率 
#5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分 
[ $? -eq 0 ] || ERROR_EXIT

:>${tmp}-result 
#編集データ存在
if [  -s ${tmp}-updList ];then
supins=$(kuniq -k1 ${tmp}-updList | toh -l',')


#編集データリスト判断語句
cat <<FIN >${tmp}-srchSql
SELECT distinct suppliercode,manageID
  FROM [account].[dbo].[Mst_Incentive_Contract]
  where delflag=0
and CalcStartDate='${calcStartDate}'
and suppliercode in (${supins})
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"

#編集データ
kuniq -k1,4  ${tmp}-updList                | 
#1.取引先CD  3.契約番号 4.決済日 5.全般料率 
while read supplierCode contractCode accountDate contractFee ;do
#編集データ存在、適用日が異なる、更新終了日
  if [ $(awk '$1=="'${supplierCode}'"' ${tmp}-result |rowc) -eq 0 ];then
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
#編集データ保存
   cat ${tmp}-updList    |
   #1.取引先CD  2.契約番号 3.決済日 4.全般料率 
   #5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分 
   selrow -e '$1=="'${supplierCode}'"' >>${tmp}-insList
   [ $? -eq 0 ] || ERROR_EXIT
 #編集データ存在、適用日は同じ、更新データ   
  else
    manageID=$(cat ${tmp}-result|awk '$1=="'${supplierCode}'"'|selcol -c2)
    [ $? -eq 0 ] || ERROR_EXIT

    cat ${tmp}-updList                      |
    #1.取引先CD  2.契約番号 3.決済日 4.全般料率 
    #5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分 
    selrow -e '$1=="'${supplierCode}'"' | 
    #1.取引先CD  2.契約番号 3.決済日 4.全般料率 
    #5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分
    selcol -c5,8                         | 
    #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分 
    kuniq -k1,4                          |
    #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分
    ssort -k1                            >${tmp}-deptList
    #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分
    [ $? -eq 0 ] || ERROR_EXIT 
#編集
    ${shld}/CGI/HANBAISRK_REG_UPDATE.CGI ${calcStartDate} ${supplierCode} ${contractCode} ${accountDate} ${contractFee} ${userCode} ${manageID} ${tmp}-deptList
    [ $? -eq 0 ] || ERROR_EXIT  
        fi
     :;done
fi
#新規データ存在
if [  -s ${tmp}-insList ];then
kuniq -k1,4  ${tmp}-insList                |
#1.取引先CD  3.契約番号 4.決済日 5.全般料率 
while read supplierCode contractCode accountDate contractFee ;do
   cat ${tmp}-insList                      |
   #1.取引先CD  2.契約番号 3.決済日 4.全般料率 
   #5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分 
   selrow -e '$1=="'${supplierCode}'"' | 
   #1.取引先CD  2.契約番号 3.決済日 4.全般料率 
   #5.部門CD 6.部門名 7.部門料率 8.部門契約計算区分
   selcol -c5,8                         | 
   #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分 
   kuniq -k1,4                          |
   #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分
   ssort -k1                            >${tmp}-insdeptList
   #1.部門CD 2.部門名 3.部門料率 4.部門契約計算区分
   [ $? -eq 0 ] || ERROR_EXIT
#新規登録
   ${shld}/CGI/HANBAISRK_REG_INSERT.CGI ${calcStartDate} ${supplierCode} ${contractCode} ${accountDate} ${contractFee} ${userCode} ${tmp}-insdeptList 
   [ $? -eq 0 ] || ERROR_EXIT
:;done
fi

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////

rm -rf ${tmp}-*
exit 0
