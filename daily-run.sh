#!/bin/bash
# Cloudflare IP 优选工具 - 每日运行脚本
cd /opt/cfnb

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始每日节点筛选..."

# 运行主程序
/app/venv/bin/python3 main.py

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 筛选完成，输出 $(wc -l < ip.txt) 个节点"
    
    # 推送到 GitHub (使用 GITHUB_TOKEN 环境变量)
    git add ip.txt config.json
    git commit -m "Update: $(date '+%Y-%m-%d') - 每日自动筛选" 2>/dev/null || echo "无变化"
    if [ -n "$GITHUB_TOKEN" ]; then
        git push https://oenlo56530-create:$GITHUB_TOKEN@github.com/oenlo56530-create/edgetunnel.git main 2>/dev/null
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 警告：GITHUB_TOKEN 未设置，跳过推送"
    fi
    
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] GitHub 推送完成"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 运行失败，退出码: $EXIT_CODE"
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 任务结束"
