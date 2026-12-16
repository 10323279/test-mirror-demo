#!/bin/bash -xv
#
# TENANTURE_EXCEL_OUTPUT.CGI >>> excel出力処理
# Usage : TENANTURE_EXCEL_OUTPUT.CGI　[<YYYYMMDD>　<YYYYMMDD>　
#
# Written by weiyongmei 2020/10/27
#////////////////////////////////////////////////////////////////////
# 初期設定
#///////////////////////////////////////////////////////////////////

#環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8
#ログディレクトリ定義
logd=/home/trial/AP/TENANTURESYUKEI/LOG
# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$


# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
tbld=/SYUKEI3/TBL                                 #共通テーブルディレクトリ
lv3d=/SYUKEI3/LV3
mstd=${lv3d}/TENANTURESYUKEI/MST                  #　マスタディレクトリ
jpgrp=/home/trial                                 #　jobgroup
pompd=${jpgrp}/APDATA/TENANTURESYUKEI/POMPA/DATA  #日々売上データ
dir=${jpgrp}/AP/TENANTURESYUKEI                   #excel出力処理
exceld=${dir}/DOWNLOAD                            #excel作成パス
shld=${dir}/CGI
# エラー時の終了処理定義
ERROR_EXIT(){
  echo '-1'
  exit -1
}
# #ヘッダ出力
echo "Content-type:application/octet-stream;charset=UTF-8"
echo ""

# #SOAP処理
dd bs=${CONTENT_LENGTH}                                           |
qsstr                                                             > ${tmp}-param
[ $(errchk ${PIPESTATUS[@]}) -ne 0 ] && ERROR_EXIT
begindate=$(readvalue -usrchDlvDateFrom ${tmp}-param|sed 's/\///g')
enddate=$(readvalue -usrchDlvDateTo ${tmp}-param|sed 's/\///g')
#前回ファイル削除
cnt=$(ls ${exceld}/*.zip|rowc)
if [ ${cnt} -gt 0 ] ;then 
 rm -f ${exceld}/*.zip
fi
#/////////////////////////////////////////////////////////////////////////
# 処理の起動
:>${tmp}-tenantResult
:>${tmp}-error
sdate -e ${begindate} ${enddate}                                                                     |
tov                                                                                                  >${tmp}-salesdates
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
### ---------売上情報----------------------------------
cat ${tmp}-salesdates                                                                                 |
tov                                                                                                   |
while read salesday;do
 [ ! -e ${pompd}/${salesday} ] && continue 
 cat  ${mstd}/MSTTENPOTENANT|kuniq -k2|ssort -k1                                                      | 
 #拠点CD（店CD）
 hejoin -v -k1 <(echo ${pompd}/${salesday}/????.gz|tov|sed 's\/\ \g' |selcol -cNF |substr -c1.1.4|ssort -k1) |
 #1店CD
 while read branch ;do 
     saleshld=/home/trial/AP/SHELL/TENANTURESYUKEI
     shl=DATAMASTER.DAYTENANTURE.SALES
     ${saleshld}/${shl} ${salesday} ${branch}
     [ $? -ne 0 ] && echo 1 >>${tmp}-error
 done                                     
 zcat ${pompd}/${salesday}/????.gz                                                                    |
 #1.テナント会社 2.拠点CD（店CD） 3.JAN 4.売れ日5.税率 6.売上金額　7.売上税抜金額 8.税金額 
 hejoin -k2 <(cat ${mstd}/MSTTENPOTENANT|kuniq -k2|ssort -k1) -                                       |
 #1.テナント会社 2.拠点CD（店CD） 3.JAN 4.売れ日5.税率 6.売上金額　7.売上税抜金額 8.税金額 
 selcol -c1,2 -c4,6 -c8 -c7                                                                           |
 #1.テナント会社 2.拠点CD（店CD） 3.売れ日4.税率 5.売上金額　6.税金額 7.売上税抜金額  
 ssort -k1,4                                                                                          |
 sumup -k1,4 -c5,7                                                                                    |
 #マスタ名称追加
 hrjoin -i_ -k1 <(cat ${tbld}/COMPANYCNV|selcol -c3 -c6|ssort -k1) -                                  |
 # 1.テナント会社 2.テナント名 3.拠点CD（店CD）　4.売れ日　5.税率(8,10) 6.売上金額　7.税金額 8.売上税抜金額 
 ssort -k1,5                                                                                          |
 sumup -k1,5 -c6,8                                                                                    |  
 hrjoin -i_ -k3  <(cat ${tbld}/BRANCH|selcol -c1,2| ssort -k1) -                                     >>${tmp}-tenantResult
 #1.テナント会社.テナント名 3.拠点CD（店CD）　4.店名 5.売れ日　6.税率(8,10) 7.売上金額　8.税金額 9.売上税抜金額
 if [ $(errchk ${PIPESTATUS[@]}) -ne 0 ] ; then 
  echo $(errchk ${PIPESTATUS[@]}) >>${tmp}-error
 fi
done
[ $(rowc ${tmp}-error) -gt 1 ] && ERROR_EXIT                        
if [ $(rowc ${tmp}-tenantResult) -eq 0 ] ; then
   echo '0'
else
  cat ${tmp}-tenantResult                                                                                |
  #1.テナント会社 2.テナント名 3.拠点CD（店CD）　4.店名 5.売れ日　6.税率(0,8,10) 7.売上金額　8.税金額 9.売上税抜金額 
  selcol -c1,2                                                                                           |  
  #1.テナント会社 2.テナント名
  kuniq -k1,2                                                                                            |
  while read tenant tenantname ;
  do 
   :>${tmp}-script_${tenant}
   sheetno=1
   awk '$1=="'${tenant}'" {print $3,$4}' ${tmp}-tenantResult                                               |
   #1.拠点CD（店CD） 2.店名
   kuniq -k1,2                                                                                            |        
   while read storecd storename;
   do 
    if [ ${sheetno} -gt 1 ];then
     echo CLONESHEET 1 ${sheetno}                                                                     >>${tmp}-script_${tenant}
    fi
    touchi '0 0 0 0' ${tmp}-tensales_${tenant}_${storecd}_08
    touchi '0 0 0 0' ${tmp}-tensales_${tenant}_${storecd}_10
    awk '$1=="'${tenant}'" && $3=="'${storecd}'" {print $5,$6,$7,$8,$9}'  ${tmp}-tenantResult             | 
    # 1.売れ日　2.税率(0,8,10) 3.売上税込金額　4.税金額 5.売上税抜金額
    ssort -k2@1                                                                                           |
    fsplit -d                                                        ${tmp}-tensales_${tenant}_${storecd}_%2  
    # 1.売れ日　2.売上税込金額　3.税金額 4.売上税抜金額 
    ojoin -k1  ${tmp}-tensales_${tenant}_${storecd}_08 ${tmp}-salesdates                                  |
    # 1.売れ日　2.売上税込金額　3.税金額 4.売上税抜金額    
    crossjoin -k1 - <(ojoin -k1  ${tmp}-tensales_${tenant}_${storecd}_10 ${tmp}-salesdates)               |
    # 1.売れ日　2.売上税込金額(8%)3.税金額(8%)4.売上税抜金額(8%)5.売上税込金額(10%)6.税金額(10%)7.売上税抜金額(10%)
    hsum -c2 -c5                                                                                          |
    # 1.売れ日　2.売上税込金額(8%)3.税金額(8%)4.売上税抜金額(8%)5.売上税込金額(10%)6.税金額(10%)7.売上税抜金額(10%)8.税込合計
    hsum -c3 -c6                                                                                          |
    # 1.売れ日　2.売上税込金額(8%)3.税金額(8%)4.売上税抜金額(8%)5.売上税込金額(10%)6.税金額(10%)7.売上税抜金額(10%)8.税込合計9.税合計
    hsum -c4 -c7                                                                                          |
    #1.売れ日　2.売上税込金額(8%)3.税金額(8%)4.売上税抜金額(8%)5.売上税込金額(10%)6.税金額(10%)7.売上税抜金額(10%)8.税込合計9.税合計10.税抜合計
    awk '$1=substr($1,1,4)"/"substr($1,5,2)"/"substr($1,7,2) {print $0}'                                  >${tmp}-tenantExcelOutPut_${tenant}_${storecd} 
    [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
    datacnt=$(($(rowc ${tmp}-tenantExcelOutPut_${tenant}_${storecd} )+4))
    sheet=$(echo ${storecd}|awk '{print int($1)}')${storename}
    echo ${sheet} ${tenantname} 売上                                                                       >${tmp}-store_${tenant}_${storecd}
    echo SHEETNAME ${sheetno} ${sheet}                                                                    >>${tmp}-script_${tenant}
    i=1
    while [ ${i} -le 10 ];do
     echo COPYSTYLE ${sheetno} 5,${i} 6,${i}:${datacnt},${i}                                             >>${tmp}-script_${tenant}
     i=$((${i}+1))
     :;done 
    echo FILLDATA ${sheetno} A5 ${tmp}-tenantExcelOutPut_${tenant}_${storecd}                            >>${tmp}-script_${tenant}
    echo FILLDATA ${sheetno} A1 ${tmp}-store_${tenant}_${storecd}                                        >>${tmp}-script_${tenant}
    sheetno=$((${sheetno}+1))
    done 
    xlsname=${exceld}/${tenantname}_税率別売上集計.xlsx
    mkExcel -t${mstd}/tenant_format.xlsx -o${xlsname} -S${tmp}-script_${tenant}
#    filedes=$(nkf -sxLw <(echo ${xlsname}))
    filedes=${xlsname}
    len=$(echo $filedes |awk '{print length($1)-1}')
    mv $xlsname ${filedes:0:$len} 
    zip -jgq ${exceld}/${begindate}-${enddate}.zip ${filedes:0:$len}
    rm ${filedes:0:$len}
   done
   #[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
   echo ''${exceld}"/"${begindate}-${enddate}.zip''
fi
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -f $tmp-*
exit 0
