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

# 检查参数数量是否正确
if [ $# -ne 3 ]; then
    echo "错误：脚本需要两个参数。"
    echo "用法: $0 <开始日期> <结束日期> <日志路径>"
    echo "示例: $0 20260102 20260125 /home/trial/AP/LOG" 
    exit 1
fi

# 将输入参数赋值给变量
start_date=$1
end_date=$2
logd=$3

if [ ! -e ${logd} ];then
  echo "日志路径不存在"
  exit 1
fi

output_file="${shld}/file_list.log" # 定义输出文件名

sdate -e $start_date $end_date |
tov                            |
while read vdate; do
  ls -l --time-style="+%Y%m%d%H%M%S" ${logd}/*"${vdate}"* | 
  awk '{print $(NF-1), $NF}'                              >> "$output_file"
:; done
