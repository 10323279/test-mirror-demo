#!/bin/bash -xv
# 脚本用法：./log_time_analyzer.sh [开始日期] [结束日期]，例如：./file_date_loop.sh 20260102 20260125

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

# 检查参数数量是否正确
if [ $# -eq 3 ]; then
  clearflg=$3
else
  clearflg=0
fi

if [ $# -ne 2 -a $# -ne 3 ]; then
    echo "错误：脚本需要两个参数。"
    echo "用法: $0 <开始日期> <结束日期> <clearflg>"
    echo "示例: $0 20260102 20260125 1"  
    exit 1
fi

tmp=/tmp/$$-$(basename $0)-$(date +%Y%m%d%H%M%S)

shld=/home/creat/WKSHL
start_date=$1
end_date=$2

output_file="${shld}/file_list.log" # 定义输出文件名

if [ ${clearflg} -eq 0 -o ! -s ${output_file} ];then
  :> ${output_file}
  ${shld}/log_time_get.sh ${start_date} ${end_date} /home/trial/LOG
  ${shld}/log_time_get.sh ${start_date} ${end_date} /home/creat/LOG
fi

process_line() {
  awk '{print $1,$2,substr($3,1,8)substr($3"00",10,6),$4}' | 
  awk '{print $0,length($3)}' |
  awk '$5==14'
}

get_time_diff() { 
  awk -v start_str="$1" -v end_str="$2" '{ 
     s=$(start_str) ;e=$(end_str) 
     start_ts = mktime(substr(s,1,4) " " substr(s,5,2) " " substr(s,7,2) " " substr(s,9,2) " " substr(s,11,2) " " substr(s,13,2)) 
     end_ts = mktime(substr(e,1,4) " " substr(e,5,2) " " substr(e,7,2) " " substr(e,9,2) " " substr(e,11,2) " " substr(e,13,2)) 
     print $0, end_ts - start_ts 
  }' 
}

# 1.time 2.file
insseq ${output_file}                                             |
awk '{print $2,$3,$1}'                                            |
# 1.time 2.file 3.index
fmtfixed -c3 -w10                                                 |
tee $tmp-file_input                                               |
grep -E '^[^ ]+ [^ ]*[a-zA-Z]\.[0-9_.]+( .*)?$'                   |
sed -E 's/^([^ ]+ )([^ ]*[a-zA-Z])\.([0-9_.]+)( .*)?$/\1\2 \3\4/' |
# 1.time 2.file 3.time1 4.index
process_line                                                      > $tmp-file_list_result.log

grep -v -E '^[^ ]+ [^ ]*[a-zA-Z]\.[0-9_.]+( .*)?$' $tmp-file_input  |
# 1.time 2.file 3.index
tee $tmp-input_ng                                                 |
grep -E '^[^ ]+ [^ ]*[0-9]+\.[^ ]*( .*)?$'                        |
sed -E 's/^([^ ]+ )([^ ]*[0-9]+)\.([^ ]*)( .*)?$/\1\2 \3\4/'      |
# 1.time 2.file 3.time1 4.index
process_line                                                      >> $tmp-file_list_result.log

grep -v -E '^[^ ]+ [^ ]*[0-9]+\.[^ ]*( .*)?$' $tmp-input_ng       |
grep -E '^([^ ]+ )(.*)([a-zA-Z]+)_(.*)$'                          |
# 1.time 2.file 3.index
sed -E 's/^([^ ]+ )([^ ]*[a-zA-Z])_([^ ]*)( .*)?$/\1\2 \3\4/'     |
# 1.time 2.file 3.time1 4.index
process_line                                                     >> $tmp-file_list_result.log

kuniq -k3@2  $tmp-file_input               |
# 1.index 2.file
hijoin -k4 - $tmp-file_list_result.log     |
# 1.endtime 2.file 3.starttime 4.index 5.file_origin 6.length
selcol -c5 -c3 -c1 -c2                     |
# 1.file_origin 2.starttime 3.endtime 4.shellname
get_time_diff 2 3                          > ${shld}/file_list_ok_${start_date}-${end_date}.log

kuniq -k4 $tmp-file_list_result.log            |
# 1.index
hejoin -v -k3 - $tmp-file_input                > ${shld}/file_list_ng_${start_date}-${end_date}.log

rm -rf $tmp-*
