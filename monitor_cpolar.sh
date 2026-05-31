#!/bin/bash

# 环境变量
if [[ -z "$PUSHDEER_KEY" ]]; then
    echo "❌ 请先设置环境变量 PUSHDEER_KEY"
    exit 1
fi

# 配置
LOG_DIR="/Users/guozhe/code/cpolar"
CHECK_SEC=60
LAST_FILE="/tmp/cpolar_last_state.txt"

# 首次运行清空记录，立即全量推送
> "$LAST_FILE"

echo "==== cpolar 多端口监控 + PushDeer 推送 ===="
echo "📂 监控目录：$LOG_DIR"
echo "==============================================="

# 严格按照你要求的 curl 格式
send_notify() {
    local title="$1"
    local desp="$2"

    echo -e "\n[推送日志] 标题：$title"
    echo "[推送日志] 内容：$desp"

    # 你指定的格式：curl -G "URL" --data-urlencode ...
    resp=$(curl -s -w "\n%{http_code}" -G "https://api2.pushdeer.com/message/push" \
        --data-urlencode "pushkey=${PUSHDEER_KEY}" \
        --data-urlencode "text=${title}" \
        --data-urlencode "desp=${desp}" \
        --data-urlencode "type=markdown")

    code=$(echo "$resp" | tail -n1)
    body=$(echo "$resp" | head -n -1)

    echo "[推送日志] HTTP状态码：$code"
    echo "[推送日志] 返回内容：$body"

    if [ "$code" -eq 200 ]; then
        echo "[推送日志] ✅ 推送成功"
    else
        echo "[推送日志] ❌ 推送失败"
    fi
}

# 主循环
while true; do
    echo -e "\n[$(date '+%Y-%m-%d %H:%M:%S')] 扫描所有日志..."
    CURRENT=$(mktemp)

    for logfile in "$LOG_DIR"/cpolar-*.log; do
        [ -f "$logfile" ] || continue

        port=$(basename "$logfile" .log | sed 's/cpolar-//')
        domain=$(grep -Eo 'https?://[0-9a-f]+\.r8\.vip\.cpolar\.cn' "$logfile" | tail -1)

        [ -n "$domain" ] && echo "$port|$domain" >> "$CURRENT"
    done

    # 对比并推送
    cat "$CURRENT" | while IFS='|' read -r port domain; do
        if ! grep -qx "$port|$domain" "$LAST_FILE"; then
            msg="端口：${port}
最新域名：${domain}"
            echo "🔔 端口 $port 域名更新：$domain"
            send_notify "cpolar 端口${port} 域名已更新" "$msg"
        fi
    done

    mv "$CURRENT" "$LAST_FILE"
    sleep $CHECK_SEC
done
