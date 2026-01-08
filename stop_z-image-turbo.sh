#!/bin/bash

###############################################################################
# Z-Image-Turbo 停止脚本
# 用途: 停止 Z-Image-Turbo Web 界面服务
# 作者: Auto-generated
# 日期: 2024-11-28
###############################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${SCRIPT_DIR}"
PID_FILE="${PROJECT_ROOT}/logs/z-image-turbo.pid"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Z-Image-Turbo 停止脚本${NC}"
echo -e "${BLUE}========================================${NC}"

# 检查 PID 文件是否存在
if [ ! -f "${PID_FILE}" ]; then
    echo -e "${YELLOW}⚠️  警告: PID 文件不存在${NC}"
    echo -e "${YELLOW}服务可能未运行或已经停止${NC}"
    
    # 尝试通过端口号查找进程
    echo -e "\n${BLUE}尝试通过端口 7120 查找进程...${NC}"
    PIDS=$(lsof -ti:7120 2>/dev/null || true)
    
    if [ -z "${PIDS}" ]; then
        echo -e "${GREEN}✓ 端口 7120 未被占用，服务已停止${NC}"
        exit 0
    else
        echo -e "${YELLOW}发现端口 7120 被以下进程占用:${NC}"
        echo "${PIDS}"
        read -p "是否强制终止这些进程？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            for pid in ${PIDS}; do
                echo -e "${YELLOW}终止进程 ${pid}...${NC}"
                kill -9 "${pid}" 2>/dev/null || true
            done
            echo -e "${GREEN}✅ 进程已终止${NC}"
        else
            echo -e "${YELLOW}操作已取消${NC}"
        fi
        exit 0
    fi
fi

# 读取 PID
PID=$(cat "${PID_FILE}")

echo -e "${BLUE}检测到服务 PID: ${PID}${NC}"

# 检查进程是否存在
if ! ps -p "${PID}" > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  警告: 进程 ${PID} 不存在${NC}"
    echo -e "${YELLOW}清理 PID 文件...${NC}"
    rm -f "${PID_FILE}"
    echo -e "${GREEN}✓ 清理完成${NC}"
    exit 0
fi

# 获取进程信息
PROCESS_INFO=$(ps -p "${PID}" -o pid,cmd --no-headers 2>/dev/null || echo "未知")
echo -e "${BLUE}进程信息: ${PROCESS_INFO}${NC}"

# 优雅停止
echo -e "\n${YELLOW}正在停止服务...${NC}"
kill "${PID}" 2>/dev/null || true

# 等待进程结束
echo -e "${YELLOW}等待进程结束...${NC}"
WAIT_TIME=0
MAX_WAIT=10

while ps -p "${PID}" > /dev/null 2>&1; do
    if [ ${WAIT_TIME} -ge ${MAX_WAIT} ]; then
        echo -e "${YELLOW}优雅停止超时，强制终止进程...${NC}"
        kill -9 "${PID}" 2>/dev/null || true
        sleep 1
        break
    fi
    sleep 1
    WAIT_TIME=$((WAIT_TIME + 1))
    echo -n "."
done

echo

# 确认进程已停止
if ps -p "${PID}" > /dev/null 2>&1; then
    echo -e "${RED}❌ 错误: 进程仍在运行${NC}"
    exit 1
else
    echo -e "${GREEN}✅ 服务已成功停止${NC}"
    
    # 清理 PID 文件
    rm -f "${PID_FILE}"
    echo -e "${GREEN}✓ PID 文件已清理${NC}"
    
    # 检查端口是否释放
    if lsof -ti:7120 > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  警告: 端口 7120 仍被占用${NC}"
    else
        echo -e "${GREEN}✓ 端口 7120 已释放${NC}"
    fi
fi

echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}服务停止完成${NC}"
echo -e "${BLUE}========================================${NC}"
