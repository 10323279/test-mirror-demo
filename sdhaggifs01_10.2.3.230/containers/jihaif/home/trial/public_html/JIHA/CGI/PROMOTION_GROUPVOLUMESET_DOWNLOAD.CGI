#!/bin/bash -xv
# PROMOTION_GROUPVOLUMESET_DOWNLOAD.CGI >>> PROMOTION GZIP 保存
# Usage : PROMOTION_GROUPVOLUMESET_DOWNLOAD.CGI <dir> <usercd> <themecd> <catcd> <markcd>
# データ
# filename: GROUPVOLUMESET_10135649.csv.zip
# 機能説明
# 　　画面から直接保存したファイルをダウンロードする
#         http://10.100.2.235:29997/~trial/JIHA/CGI/PROMOTION_GROUPVOLUMESETDOWNLOAD.CG?dir=GROUPVOLUMESET&usercd=10135649&&themecd=22&catcd=_&markcd=1
#/755権限の変更

# 走行ログの記録
logd=/home/trial/AP
#echo   "${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
#exec 2> ${logd}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$
exec 2>/dev/null  #本番稼働時、是非ＬＯＧを記録しないで、上記の2行をコメントする

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
#export PATH=/home/SMART_TRIAL:/home/SMART:$PATH
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:/${PATH}
export LANG=ja_JP.UTF-8

source /home/trial/.bashrc
export HOME=/home/trial
# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
download=/home/trial/APDATA/PROMOTION_DOWNLOAD
jobcon=${SMART_JOBCON}
tbld=/${jobcon}/TBL
sys=/home/trial/SYS

# エラー時の終了処理定義
ERROR_TOUCH(){
  echo "データ取得エラーがある"
  exit 1
}

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////
echo ${QUERY_STRING} |qsstr     >${tmp}-query

dir=$(readvalue -u "dir" ${tmp}-query)             #ファイルの直前のディレクトリ
usercd=$(readvalue -u "usercd" ${tmp}-query)       #ファイル名前
themecd=$(readvalue -u "themecd" ${tmp}-query)
catcd=$(readvalue -u "catcd" ${tmp}-query)
markcd=$(readvalue -u "markcd" ${tmp}-query)
jancd=$(readvalue -u "jancd" ${tmp}-query)
deptcatstr=$(readvalue -u "deptcatstr" ${tmp}-query)

# ヘッダ出力
echo "Content-type:text/plain;charset=UTF-8"
echo ""

#CSVファイルを作成
mkdir -p ${download}/${dir}
rm -fr ${download}/${dir}/*${usercd}*

svflg=$(cat ${tbld}/LIST.PROMOTIONDBGET_PG.WEBSELECT.IF     |awk '$1=="PROMOTION_GROUPVOLUMESET_DOWNLOAD.CGI"{print $2}'|head -1)

dbflg=$(cat /home/DB/SQLSVR_CONN | awk '$1=="'${svflg}'"{print $2}')
user=$(cat /home/DB/SQLSVR_CONN | awk '$1=="'${svflg}'"{print $3}')
possword=$(cat /home/DB/SQLSVR_CONN | awk '$1=="'${svflg}'"{print $4}')

#if [ ${SMART_SVFLG} == "HONBAN" ];then
#dbflg="10.2.2.149"
#else
#dbflg="10.100.1.44"
#fi

rm -rf ${download}/${dir}_${usercd}.csv.zip

echo ${themecd}        |
sed 's/,/ /g'          |
tov                    |
kuniq -k1              |
while read theme;do

${sys}/GROUPVOLUMESET.py ${theme} ${usercd} ${catcd} ${markcd} ${tmp} ${dbflg} ${jancd} ${deptcatstr} ${user} ${possword}

rowc=$(cat ${tmp}-dbdata-${theme} | rowc)

if [ ${rowc} -le 1 ];then

cat ${tmp}-dbdata-${theme}              |
nkf -W8 -sxLw                           >${download}/${dir}/${dir}_${usercd}_${theme}.csv
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH

else
cat ${tmp}-dbdata-${theme}   |head -n2                 >${tmp}-subject

cat ${tmp}-dbdata-${theme}   |head -n3 | tail -n1      |
sed 's/最大[0-9]*/最大/g;s/最小[0-9]*/最小/g' >${tmp}-subject-sed

cat ${tmp}-dbdata-${theme} |tail -n+4            |
cat ${tmp}-subject ${tmp}-subject-sed - |
nkf -W8 -sxLw                           >${download}/${dir}/${dir}_${usercd}_${theme}.csv
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_TOUCH
fi
:;done

# CSVのZIP作成
cd ${download}/${dir}/
zip -mq ${download}/${dir}/${dir}_${usercd}.csv.zip *${usercd}* #-mファイルの移動、元ファイルがなくなります。
outfile=${download}/${dir}_${usercd}.csv.zip
echo ${outfile}


#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////


# 終了
rm -rf ${tmp}-* &>/dev/null
exit 0
