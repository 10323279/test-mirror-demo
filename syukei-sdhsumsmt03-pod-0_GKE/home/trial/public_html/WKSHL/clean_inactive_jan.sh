#!/bin/bash -xv
#
# clean_inactive_jan.sh >>> 非アクティブJANの照会
#
# Usage : clean_inactive_jan.sh
#
# Written by : gao.changshui / Date : 2025-08-05

HOME=/home/creat
# 走行ログの記録
echo   "${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${HOME}/LOG/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART:/home/SMART_TRIAL:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8


 
# 変数の定義
tmp=/tmp/$$-$_$(date +%Y%m%d%H%M%S)
logd=${HOME}/LOG
semd=${HOME}/SEMAPHORE
shld=/home/trial/WKSHL
sday=$(date +%Y%m%d)  #対象日

if [ $# -eq 1 ];then
  flg=$1 # 1:ure ,2:order ,3:tanaorosi
  stdate=$(sdate ${sday}/-3d)
  eddate=$(sdate ${sday}/+7d)
elif [ $# -eq 3 ];then
  flg=$1 # 1:ure ,2:order ,3:tanaorosi
  stdate=$2
  eddate=$3
else
  exit 1
fi

# 開始時刻の記録
echo "${HOSTNAME} $(basename $0) START $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT
touch ${semd}/$(basename $0).${HOSTNAME}.START.${sday}

# エラー時の終了処理定義
ERROR_EXIT(){
   touch ${semd}/$(basename $0).${HOSTNAME}.ERROR.${sday}
   rm -rf ${tmp}-*
   exit 1
}

#/////////////////////////////////////////////////////////////////////////
# 処理部
#/////////////////////////////////////////////////////////////////////////

sdate -e $stdate $eddate |
tov                      > $tmp-kikanlist
[ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

if [ ${flg} -eq 1 ];then
  mstjan=/SYUKEI3/TBL/JAN_NAME
  datad=/SYUKEI3/LV3/DAILY_DAY_D
  outd=${shld}/OUTDATA/URE
  
  mkdir -p ${outd}
  #:> ${outd}/JAN_URE_OK

  cat $tmp-kikanlist                      |
  # 1.日付
  while read day;do
    [ -e ${datad}/${day} ] || continue
    echo ${datad}/${day}/*                |
    tov                                   |
    xargs zcat                            |
    kuniq -k10                            |
    awk '{print $1,"'${day}'","'${day}'"}'> $tmp-ure
    # 1.jan 2.stdate 3.enddate
    [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

    if [ ! -s ${outd}/JAN_URE_OK ];then
      mv $tmp-ure ${outd}/JAN_URE_OK
    else
      cp ${outd}/JAN_URE_OK ${tmp}-kizonure
      # 1.jan 2.stdate 3.enddate
      [ $? -eq 0 ] || ERROR_EXIT
      
      hejoin -v -k1 $tmp-ure ${tmp}-kizonure   > $tmp-old_jan
      # 1.jan 2.stdate 3.enddate
      [ $? -eq 0 ] || ERROR_EXIT

      hejoin -v -k1 ${tmp}-kizonure $tmp-ure  |
      awk '{print $1,"'${day}'","'${day}'"}'  > $tmp-add_jan
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
      
      hijoin -k1 $tmp-ure ${tmp}-kizonure              |
      # 1.jan 2.stdateNew 3.enddateNew 4.stdateOld 5.enddateOld
      awk '{print $1,($2<$4)?$2:$4,($3>$5)?$3:$5}'     |
      # 1.jan 2.stdate 3.enddate
      cat - $tmp-add_jan  $tmp-old_jan                 |
      ssort -k1                                        > ${outd}/JAN_URE_OK
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
    fi
  :; done

  hejoin -k1 -v ${outd}/JAN_URE_OK ${mstjan} > ${outd}/JAN_URE_NG
  [ $? -eq 0 ] || ERROR_EXIT
fi

if [ ${flg} -eq 2 ];then
  mstjan=/SYUKEI2/TBL/JAN_NAME
  datad=/SYUKEI2/LV3/HACHU/HIBETU_TANPIN_HACHU
  outd=${shld}/OUTDATA/ORDER
  mkdir -p ${outd}
  #:> ${outd}/JAN_HACHU_OK

  cat $tmp-kikanlist                      |
  # 1.日付
  while read day;do
    [ -e ${datad}/${day}.gz ] || continue
    zcat ${datad}/${day}.gz               |
    kuniq -k2                             |
    # 1.jan
    awk '{print $1,"'${day}'","'${day}'"}'> $tmp-order
    # 1.jan 2.stdate 3.enddate
    [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

    if [ ! -s ${outd}/JAN_HACHU_OK ];then
      mv $tmp-order ${outd}/JAN_HACHU_OK
    else
      cp ${outd}/JAN_HACHU_OK ${tmp}-kizonorder
      # 1.jan 2.stdate 3.enddate
      [ $? -eq 0 ] || ERROR_EXIT
      
      hejoin -v -k1 $tmp-order ${tmp}-kizonorder  > $tmp-old_jan
      # 1.jan 2.stdate 3.enddate
      [ $? -eq 0 ] || ERROR_EXIT

      hejoin -v -k1 ${tmp}-kizonorder $tmp-order   |
      awk '{print $1,"'${day}'","'${day}'"}'       > $tmp-add_jan
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
      
      hijoin -k1 $tmp-order ${tmp}-kizonorder      |
      # 1.jan 2.stdateNew 3.enddateNew 4.stdateOld 5.enddateOld
      awk '{print $1,($2<$4)?$2:$4,($3>$5)?$3:$5}' |
      # 1.jan 2.stdate 3.enddate
      cat - $tmp-add_jan  $tmp-old_jan             |
      ssort -k1                                    > ${outd}/JAN_HACHU_OK
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
    fi
  :;done

  hejoin -k1 -v ${outd}/JAN_HACHU_OK ${mstjan} > ${outd}/JAN_HACHU_NG
  [ $? -eq 0 ] || ERROR_EXIT
fi

if [ ${flg} -eq 3 ];then
  mstjan=/SYUKEI2/TBL/JAN_NAME
  datad=/SYUKEI2/LV3/TANAOROSI/TANAOROSI_MEISAI

  outd=${shld}/OUTDATA/TANAOROSI
  mkdir -p ${outd}
  #:> ${outd}/JAN_TANAOROSI_OK

  cat $tmp-kikanlist                      |
  # 1.日付
  while read day;do
    [ -e ${datad}/${day}.gz ] || continue
    zcat ${datad}/${day}.gz               |
    kuniq -k6                             |
    # 1.jan
    awk '{print $1,"'${day}'","'${day}'"}'> $tmp-tanaorosi
    # 1.jan 2.stdate 3.enddate
    [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

    if [ ! -s ${outd}/JAN_TANAOROSI_OK ];then
      mv $tmp-tanaorosi ${outd}/JAN_TANAOROSI_OK
    else
      cp ${outd}/JAN_TANAOROSI_OK ${tmp}-kizontanaorosi

      hejoin -v -k1 $tmp-tanaorosi ${tmp}-kizontanaorosi   > $tmp-old_jan
      # 1.jan 2.stdate 3.enddate
      [ $? -eq 0 ] || ERROR_EXIT
      
      hejoin -v -k1 ${tmp}-kizontanaorosi $tmp-tanaorosi   |
      awk '{print $1,"'${day}'","'${day}'"}'               > $tmp-add_jan
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
      
      hijoin -k1 $tmp-tanaorosi ${tmp}-kizontanaorosi    |
      # 1.jan 2.stdateNew 3.enddateNew 4.stdateOld 5.enddateOld
      aawk '{print $1,($2<$4)?$2:$4,($3>$5)?$3:$5}'      |
      # 1.jan 2.stdate 3.enddate
      cat - $tmp-add_jan $tmp-old_jan                    |
      ssort -k1                                          > ${outd}/JAN_TANAOROSI_OK
      [ $(errchk ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT
    fi
  :;done

  hejoin -k1 -v ${outd}/JAN_TANAOROSI_OK ${mstjan} > ${outd}/JAN_TANAOROSI_NG
  [ $? -eq 0 ] || ERROR_EXIT

fi

#/////////////////////////////////////////////////////////////////////////
# 終了処理
#/////////////////////////////////////////////////////////////////////////
# 終了時刻の記録
echo "${HOSTNAME} $(basename $0) END $(date +%Y%m%d%H%M%S)" >> ${logd}/UPCNT
touch ${semd}/$(basename $0).${HOSTNAME}.END.${sday}

# 終了
rm -rf ${tmp}-*
exit 0
