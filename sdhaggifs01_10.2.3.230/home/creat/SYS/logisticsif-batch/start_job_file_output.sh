#!/bin/bash

# 检查参数数量
if [ $# -lt 1 ]; then
    echo "lack main method path!"
    exit -1
fi

# 云job名
JOB_NAME="batch-file-output-job"
# 容器名称
CONTAINER_NAME=batch-job-container
# 执行的main方法路径
MAIN_METHOD_PATH=$1

# 检查是否提供了第二个参数
if [ "$#" -ge 2 ]; then
    # 如果提供了第二个参数，则将其添加参数列表后
    # 使用空格作为分隔符，以便在execute_job_file_output.sh中正确处理多个参数
    PARAMS="$JOB_NAME $MAIN_METHOD_PATH $2"
else
    # 如果没有提供第二个参数，则使用原始的参数列表
    PARAMS="$JOB_NAME $MAIN_METHOD_PATH"
fi

echo "JOB_NAME: $JOB_NAME"
echo "MAIN_METHOD_PATH: $MAIN_METHOD_PATH"

ERROR_EXIT(){
  # henimos设定-1为失败 1为警告
  exit -1
}

echo "PARAMS: " $PARAMS

docker exec $CONTAINER_NAME /bin/bash -c "cd /usr/local/cloud/ && ./execute_job_file_output.sh $PARAMS 2>&1"
[ $? -ne 0 ] && ERROR_EXIT

exit 0