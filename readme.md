
nohup ./monitor_cpolar.sh > monitor.log 2>&1 &
# cpolar 多端口域名监控脚本

自动监控 cpolar 日志，域名变化时通过 PushDeer 推送通知。

## 功能
- 监控所有 cpolar-端口.log
- 自动识别端口号
- 域名变更推送
- 首次启动立即推送
- PushDeer Markdown 格式通知

## 使用方法

### 1. 设置环境变量
```bash
export PUSHDEER_KEY="你的PushDeer Key"
