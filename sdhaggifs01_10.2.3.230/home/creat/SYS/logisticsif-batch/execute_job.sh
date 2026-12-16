#!/bin/bash

# 检查参数数量
if [ $# -lt 1 ]; then
    echo "lack job name !"
    exit 1
fi

# 设置变量
JOB_NAME=$1
REGION="asia-northeast2"
PARAM_TWO="table_alias_name"
CUSTOM_REGION=""
ENV_VARS=()
TRADITIONAL_SECOND_PARAM=""

ERROR_EXIT(){
  exit 1
}

# 如果jobname在一个字符串数组里存在的 修改REGION="asia-northeast1"
if [ "$JOB_NAME" = "batch-md-wms-yokomochi-job" ]; then
    REGION="asia-northeast1"
    PARAM_TWO="SUPPLIER_CODE"
fi

if [ "$JOB_NAME" = "batch-gcs-to-ftp-store-sekisou-job" ]; then
    REGION="asia-northeast1"
fi

# 解析参数：从第二个参数开始
shift
while [ $# -gt 0 ]; do
    if [[ "$1" == --region=* ]]; then
        # 提取 --region=xxx 的值
        CUSTOM_REGION="${1#--region=}"
    elif [[ "$1" == --env-var=* ]]; then
        # 提取 --env-var=key=value 的值
        ENV_VARS+=("${1#--env-var=}")
    elif [ -z "$TRADITIONAL_SECOND_PARAM" ]; then
        # 如果第二个参数不是以 -- 开头，按原有逻辑处理（向后兼容）
        TRADITIONAL_SECOND_PARAM="$1"
    fi
    shift
done

# 如果指定了自定义 REGION，则使用它；否则使用默认的 REGION
FINAL_REGION="${CUSTOM_REGION:-$REGION}"

# 构建环境变量参数
ENV_VARS_STR=""
if [ -n "$TRADITIONAL_SECOND_PARAM" ]; then
    # 原有逻辑：使用 PARAM_TWO
    ENV_VARS_STR="--update-env-vars=$PARAM_TWO=$TRADITIONAL_SECOND_PARAM"
fi

# 添加自定义环境变量
for env_var in "${ENV_VARS[@]}"; do
    if [ -z "$ENV_VARS_STR" ]; then
        ENV_VARS_STR="--update-env-vars=$env_var"
    else
        ENV_VARS_STR="$ENV_VARS_STR,$env_var"
    fi
done

# 构建执行参数
EXECUTE_PARAMS="$JOB_NAME --wait --region=$FINAL_REGION"
if [ -n "$ENV_VARS_STR" ]; then
    EXECUTE_PARAMS="$EXECUTE_PARAMS $ENV_VARS_STR"
fi

gcloud run jobs execute $EXECUTE_PARAMS
[ $? -ne 0 ] && ERROR_EXIT

exit 0