#!/bin/bash

# 检查是否传入端口参数
if [ $# -ne 1 ]; then
    echo "用法: $0 <端口号>"
    echo "示例: $0 8080"
    exit 1
fi

PORT=$1
LOG_DIR="/Users/guozhe/code/cpolar"
LOG_FILE="$LOG_DIR/cpolar-$PORT.log"

# 自动创建日志目录（不存在则创建）
mkdir -p "$LOG_DIR"

# 杀掉已存在的 cpolar 进程
pkill -f "cpolar http $PORT" >/dev/null 2>&1

# 关键：加 -log=stdout
echo "启动 cpolar $PORT，日志：$LOG_FILE"
nohup cpolar http -log=stdout "$PORT" > "$LOG_FILE" 2>&1 &

echo "✅ 启动完成！实时日志查看命令："
echo "tail -f $LOG_FILE
