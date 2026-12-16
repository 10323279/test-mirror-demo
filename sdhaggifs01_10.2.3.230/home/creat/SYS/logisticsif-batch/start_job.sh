#!/bin/bash

# 检查参数数量
if [ $# -lt 1 ]; then
    echo "lack job name !"
    exit -1
fi

JOB_NAME=$1
# 容器名称
CONTAINER_NAME=batch-job-container

# 构建参数：传递所有参数（保持原有逻辑，同时支持新参数格式）
shift
PARAMS="$JOB_NAME"
if [ $# -gt 0 ]; then
    # 将所有剩余参数传递给 execute_job.sh
    PARAMS="$PARAMS $@"
fi

echo "JOB_NAME: $JOB_NAME"

ERROR_EXIT(){
  # henimos设定-1为失败 1为警告
  exit -1
}

docker exec "$CONTAINER_NAME" /bin/bash -c "cd /usr/local/cloud/ && ./execute_job.sh $PARAMS 2>&1"
[ $? -ne 0 ] && ERROR_EXIT

exit 0