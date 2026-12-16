#!/bin/bash

# 检查参数数量
if [ $# -lt 1 ]; then
    echo "lack main method path!"
    exit -1
fi

# 云job名
JOB_NAME="batch-file-to-database-job"
# 容器名称
CONTAINER_NAME=batch-job-container

# 执行的main方法路径
MAIN_METHOD_PATH=$1

# 检查是否提供了第二个参数
if [ "$#" -ge 2 ]; then
    # 如果提供了第二个参数，则将其添加到$JOB_NAME后
    PARAMS="$MAIN_METHOD_PATH $2"
else
    # 如果没有提供第二个参数，则使用原始的$JOB_NAME
    PARAMS="$MAIN_METHOD_PATH"
fi


echo "JOB_NAME: $JOB_NAME"
echo "MAIN_METHOD_PATH: $MAIN_METHOD_PATH"

ERROR_EXIT(){
  exit -1
}

docker exec $CONTAINER_NAME /bin/bash -c "cd /usr/local/cloud/ && ./execute_job_file_to_database.sh $JOB_NAME $PARAMS 2>&1"
[ $? -ne 0 ] && ERROR_EXIT

exit 0
