#!/bin/bash -xv
#
# HANBAISRK_TORIKOMI.CGI >>> 販売奨励金料率取込
# Usage : HANBAISRK_TORIKOMI.CGI
#
# Author :linxue Date :20230809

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

ERROR_EXIT(){
  exit 1
}

# ヘッダ出力
echo "Content-type:text/html;charset=UTF-8"
echo ""

# SOAP処理
dd count=$CONTENT_LENGTH bs=1                              |
qsstr -l_ -i_                                              >  ${tmp}-param
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

srchDate=$(readvalue -usrchDate  ${tmp}-param)
[ -z ${srchDate} ] && ERROR_EXIT
updList=$(readvalue -uupdList  ${tmp}-param)
[ -z ${updList} ] && ERROR_EXIT
userCode=$(readvalue -uuserCode  ${tmp}-param)    #店舗リスト


#/////////////////////////////////////////処理部/////////////////////////////////////////////
#///////////////////////////////////////////////////////////////////////////////////////////

if [ ${updList} != "_" ];then
echo ${updList} > ${tmp}-updList
fi
:>${tmp}-updDataList
if [ -s ${tmp}-updList ];then
cat ${tmp}-updList                   |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
sed 's/ //g'                         |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
sed 's/<@>/ /g'                      |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
tov                                  |
sed 's/ //g'                         |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
sed 's/,/ /g'                        |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
sed '/^$/d'                          |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
selcol -c1,10                        |
#1.更新区分 2.取引先CD 3.取引先名 4.契約番号 5.決済日 
#6.全般料率 7.部門CD 8.部門名 9.部門料率 10.部門契約計算区分
insseq                               > ${tmp}-updDataList
#1.行番号 2.更新区分 3.取引先CD 4.取引先名 5.契約番号 6.決済日 
#7.全般料率 8.部門CD 9.部門名 10.部門料率 11.部門契約計算区分
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
fi

${shld}/CGI/HANBAISRK_TORIKOMI_CHECK.CGI ${srchDate} ${tmp} 
[ $? -eq 0 ] || ERROR_EXIT 
${shld}/CGI/HANBAISRK_TORIKOMI_INSERT.CGI  ${srchDate} ${userCode} ${tmp}
[ $? -eq 0 ] || ERROR_EXIT

echo '[{"error":"0","errorDataList":[]}]'
#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////

rm -rf ${tmp}-*
exit 0
