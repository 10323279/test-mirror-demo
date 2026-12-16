#!/bin/bash -xv
#
# BUTURYUHI_SIME.CGI >> 物流FEE確定入力
# Usage : BUTURYUHI_SIME.CGI
#
# Written by chen.baoliang /Date :24 20160321
# Modified by xuejiao /Date :20200413

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////

# 環境変数設定
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

#ログディレクトリ定義
logd=/home/trial/AP/MISYUKIN/LOG
#20170307 ADD start
mskd=/SYUKEI1/LV3/MISYUKIN                                # 未収金ディレクトリ
#20170307 ADD end

# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# ディレクトリ定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d)_$(date +%H%M%S)
shld=/home/trial/AP/MISYUKIN/CGI

# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""

# SOAP処理
dd bs=$CONTENT_LENGTH > $tmp-soap
[ $? -eq 0 ] || ERROR_EXIT

cat $tmp-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > $tmp-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

# パラメータ取得
accdate=$(readvalue -u "srhDate" $tmp-param)
radioType=$(readvalue -u "srhType" $tmp-param)  #10154310 20200413追加

#20170307 ADD start
# エラー時の終了処理定義
ERROR_EXIT(){
  if [ $# -gt 0 ]; then
     if [ ${accdate} -eq 0 ]; then
        echo "error: この締月は確定していました。"
     else
        echo "error: $1 まだ生成してありません。確認してください。"
     fi
  fi
  exit 1
}

#財務計上日
accdaterbt=$(selcol -c1 ${mskd}/TBL/MSTACCOUNTDATE) 
#財務計上月
accmonthrbt=$(sdate ${accdaterbt:0:6}m)

#画面から締月
smonth=$(sdate  ${accdate:0:6}m)

if [ ${smonth} -ne ${accmonthrbt} ];then
    echo "error:指定締月月度ではありません。" >${tmp}-result
    [ $? -eq 0 ] || ERROR_EXIT
fi
#20170307 ADD end

#20200413 ADD start
if [ ! -e ${tmp}-result -a ${radioType} -eq 2 ];then

    #データ獲得
    ${shld}/DISTRI.MONTHMSK.ABM_TRANSFLG_GET
    [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

    sudo -u creat cat ${mskd}/TBL/MSTABMDATE |
    substr -c1.1.6                        |
    selrow -e '$1=="'${smonth}'"'         >${tmp}-ABMDATE
    [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

    abmCnt=$(rowc ${tmp}-ABMDATE)
    if [ ${abmCnt} -eq 0 ];then
        echo "error:指定締月月度ではありません。" >${tmp}-result
        [ $? -eq 0 ] || ERROR_EXIT
    else
        awk '{if($2==0){print "error:指定締月月度まだ未確定。"}}' ${tmp}-ABMDATE    >${tmp}-result
        [ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
    fi
fi
#20200413 ADD end

# 結果表示
cat ${tmp}-result

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了
rm -Rf ${tmp}-* &> /dev/null
exit 0
