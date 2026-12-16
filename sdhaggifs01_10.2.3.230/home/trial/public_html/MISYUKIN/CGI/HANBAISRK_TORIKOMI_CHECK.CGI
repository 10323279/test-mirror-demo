#!/bin/bash -xv
#
# HANBAISRK_TORIKOMI_CHECK.CGI >>> 販売奨励金料率取込データチェック
# Usage : HANBAISRK_TORIKOMI_CHECK.CGI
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
[ $# -eq 2 ] || exit 1
calcStartDate=$1
tmp=$2

# 変数定義
#tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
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


#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////
#取引先CDリスト
sups=$(kuniq -k3 ${tmp}-updDataList | toh -l',')

#適用日判断語句
cat <<FIN >${tmp}-srchSql
SELECT *
  FROM [account].[dbo].[Mst_Incentive_Contract]
  where  delflag=0
   and CalcStartDate<'${calcStartDate}'
  and CalcEndDate>'${calcStartDate}'
and CalcEndDate<>'2070-12-31'
and suppliercode in (${sups})
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"

#データが存在し、メッセージを返す
if [  -s ${tmp}-result ];then
     echo '[{"error":"現テーブル中に同一キーのレコードが複数存在しています","errorDataList":[]}]'
     exit 1
fi

#取引先CD判断語句
cat <<FIN >${tmp}-supSql
select distinct supplierCD from MasterDB.dbo.Suppliers
where supplierCD in (${sups})
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-supSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
#データが存在し、メッセージを返す
if [  -s ${tmp}-result ];then
     cat ${tmp}-updDataList         |
     #1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
     #7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
     selcol -c3 -c1                 |
     #1.取引先CD  2.行番号 
     ssort -k1                      |
     hejoin -v -k1 ${tmp}-result -  |
     #1.取引先CD  2.行番号 
     awk '{print $2,"取引先コードが不正です。"}'  >>${tmp}-errorDataList
    [ $? -eq 0 ] || ERROR_EXIT 
  else
     cat  ${tmp}-updDataList   |
     #1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
     #7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
     awk '{print $1,"取引先コードが不正です。"}'  >>${tmp}-errorDataList
     [ $? -eq 0 ] || ERROR_EXIT
fi  
if [  -s ${tmp}-errorDataList ];then
cat ${tmp}-updDataList                    |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
hejoin -v -k1 ${tmp}-errorDataList -      >${tmp}-supDataList
else
cat  ${tmp}-updDataList                     >${tmp}-supDataList
fi


#新規データリスト
cat ${tmp}-supDataList                    |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
awk '($2=='1' ) {print $0}'               |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
selcol -c3 -c1                            >${tmp}-supList
#1.取引先CD  2.行番号   
[ $? -eq 0 ] || ERROR_EXIT

#編集データリスト
cat ${tmp}-supDataList                    |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
awk '($2=='2' ) {print $0}'               |
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
selcol -c3 -c1                            >${tmp}-updSupList
#1.取引先CD  2.行番号 
[ $? -eq 0 ] || ERROR_EXIT

#新規データリスト判断
if [  -s ${tmp}-supList ];then
#新規取引先CDリスト
supins=$(kuniq -k1 ${tmp}-supList | toh -l',')
#新規取引先CD判断語句
cat <<FIN >${tmp}-srchSql
SELECT distinct suppliercode
  FROM [account].[dbo].[Mst_Incentive_Contract]
  where delflag=0
and suppliercode in (${supins})
and CalcEndDate>='${calcStartDate}'
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-srchSql >${tmp}-result 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
#データが存在し、メッセージを返す
if [  -s ${tmp}-result ];then
     cat ${tmp}-result           |
     #1.取引先CD 
     ssort -k1                   |
     hejoin -k1 - ${tmp}-supList |
     #1.取引先CD  2.行番号 
     awk '{print $2,"すでに指定キーのデータが存在します。"}'  >>${tmp}-errorDataList
    [ $? -eq 0 ] || ERROR_EXIT 
fi
fi


#編集データリスト判断
if [  -s ${tmp}-updSupList ];then
#編集取引先CDリスト
supins=$(kuniq -k1 ${tmp}-updSupList | toh -l',')
#編集取引先CD判断語句
cat <<FIN >${tmp}-updSrchSql
SELECT distinct suppliercode
  FROM [account].[dbo].[Mst_Incentive_Contract]
  where delflag=0
and suppliercode in (${supins})
FIN

jd2s.jar -s${server}:${db}:${user}:${pwd} -q ${tmp}-updSrchSql >${tmp}-updResult 2>${tmp}-error2
#データ抽出
[ $? -eq 0 ] || ERROR_EXIT "対象テーブルからデータ抽出は失敗した"
#データが存在しない、メッセージを返す
if [  -s ${tmp}-updResult ];then
     cat ${tmp}-updResult |
     #1.取引先CD 
     ssort -k1         |
     hejoin -v -k1 - ${tmp}-updSupList |
     #1.取引先CD  2.行番号 
     awk '{print $2,"指定キーのデータが存在しません。"}'  >>${tmp}-errorDataList
     [ $? -eq 0 ] || ERROR_EXIT
else
     cat  ${tmp}-updSupList   |
     #1.取引先CD  2.行番号 
     awk '{print $2,"指定キーのデータが存在しません。"}'  >>${tmp}-errorDataList
     [ $? -eq 0 ] || ERROR_EXIT
fi  
fi
#エラーデータ存在、結果の戻り
if [  -s ${tmp}-errorDataList ];then
echo "[{\"error\":\"1\",\"errorDataList\":["
cat ${tmp}-errorDataList                                          |
# 1.行番号 2.エラーメッセージ
awk '{print sprintf("%s %s ",$1,$2)}'  |
# 1.行番号 2.エラーメッセージ
render -i -lPROJECTJSON ${tbld}/hanbaisrk_error_json_model    |
toh -l","
# 1.行番号 2.エラーメッセージ
echo "]}"
echo "]"
exit 1
fi  
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


rm -rf ${tmp}-*
exit 0
