#!/bin/bash -xv
#
# MDREADERROR_LIST.CGI >> MD取込エラーファイルリスト抽出
# Usage : MDREADERROR_LIST.CGI
#
# Written by luhuabin /Date : 20180315

#/////////////////////////////////////////////////////////////////////////
# 初期設定
#/////////////////////////////////////////////////////////////////////////
# パスの定義
export PATH=/home/SMART_TRIAL:/home/SMART:/usr/local/bin:${PATH}
export LANG=ja_JP.UTF-8

HOME=/home/trial
logd=${HOME}/AP/EDISYSTEM/LOG                     # ログディレクトリ
# 走行ログの記録
echo   "${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$" &> /dev/null
exec 2> ${logd}/LOG.$(basename $0).$(date +%Y%m%d)_$(date +%H%M%S)_$$

# 変数の定義
tmp=/tmp/$$-$(basename $0)_$(date +%Y%m%d%H%M%S)
filePath=/SYUKEI1/LV3/MDREADERROR/FILELIST                       # 処理したファイルパス

# ヘッダ出力
echo "Content-type:text/xml;charset=UTF-8"
echo ""


# エラー時の終了処理定義
ERROR_EXIT(){
  exit 1
}

# SOAP処理
dd bs=$CONTENT_LENGTH > ${tmp}-soap
[ $? -eq 0 ] || ERROR_EXIT

cat ${tmp}-soap     |
qsstr -i "VALUE" | sed 's/VALUE//g' > ${tmp}-param
[ $(errchk  ${PIPESTATUS[@]}) -eq 0 ] || ERROR_EXIT

# パラメータ取得
sday=$(readvalue -u "sday" ${tmp}-param)
eday=$(readvalue -u "eday" ${tmp}-param)
filetype=$(readvalue -u "filetype" ${tmp}-param)


# 1.ファイル種類 2.日時 3.ファイル名前


# 日付ファイル取得
sdate -e ${sday} ${eday} | tov                |
while read srcdate; do
  [ ! -e ${filePath}/${srcdate}-* ] && continue
  if [ "${filetype}" == "_" -o "${filetype}" == "0" ]; then
    ls -1 ${filePath}/${srcdate}-*            |
    while read fp; do
      cat ${fp}                               |
      grep -v "processed-cache.txt"           |
      awk '{print gensub(/.*-/,"","g","'${fp}'"),'${srcdate}',$1}'      >>${tmp}-rslt
    done
  else
    [ ! -e ${filePath}/${srcdate}-${filetype} ] && continue
    cat ${filePath}/${srcdate}-${filetype}       |
    grep -v "processed-cache.txt"                |
    awk '{print "'${filetype}'",'${srcdate}',$1}'             >>${tmp}-rslt
  fi
: ; done

touch ${tmp}-rslt
cat ${tmp}-rslt

# 終了処理
rm -rf ${tmp}* &>/dev/null
exit 0
