#!/bin/bash -xv
# 脚本用法：./log_time_get.sh [开始日期] [结束日期]，例如：./log_time_get.sh 20260102 20260125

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

shld=/home/creat/WKSHL

get_time_diff() {
    awk -v start_str="$1" -v end_str="$2" '{
        s=$(start_str) ;e=$(end_str)
        start_ts = mktime(substr(s,1,4) " " substr(s,5,2) " " substr(s,7,2) " " substr(s,9,2) " " substr(s,11,2) " " substr(s,13,2))
        end_ts = mktime(substr(e,1,4) " " substr(e,5,2) " " substr(e,7,2) " " substr(e,9,2) " " substr(e,11,2) " " substr(e,13,2))
        print $0, end_ts - start_ts
    }'
}

cat ./file_list_ok.log |head |get_time_diff 3 4
