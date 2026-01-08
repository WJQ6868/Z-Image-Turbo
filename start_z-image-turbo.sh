#!/bin/bash

###############################################################################
# Z-Image-Turbo 启动脚本
# 用途: 启动 Z-Image-Turbo Web 界面服务
# 端口: 7120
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
LOG_DIR="${PROJECT_ROOT}/logs"
WEB_APP="${PROJECT_ROOT}/web_interface/app.py"
CONDA_ENV="z-image-turbo"

# 创建日志目录
mkdir -p "${LOG_DIR}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Z-Image-Turbo 启动脚本${NC}"
echo -e "${BLUE}========================================${NC}"

# 检查是否已经运行
if [ -f "${PID_FILE}" ]; then
    OLD_PID=$(cat "${PID_FILE}")
    if ps -p "${OLD_PID}" > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  警告: Z-Image-Turbo 服务已在运行 (PID: ${OLD_PID})${NC}"
        echo -e "${YELLOW}如需重启，请先运行: ./stop_z-image-turbo.sh${NC}"
        exit 1
    else
        echo -e "${YELLOW}检测到残留 PID 文件，将清理...${NC}"
        rm -f "${PID_FILE}"
    fi
fi

# 检查 conda 环境
echo -e "\n${BLUE}[1/5] 检查 Conda 环境...${NC}"
if ! command -v conda &> /dev/null; then
    echo -e "${RED}❌ 错误: conda 未找到${NC}"
    echo -e "${YELLOW}请确保 conda 已安装并在 PATH 中${NC}"
    exit 1
fi

# 初始化 conda
CONDA_BASE=$(conda info --base)
source "${CONDA_BASE}/etc/profile.d/conda.sh"

# 检查环境是否存在
if ! conda env list | grep -q "^${CONDA_ENV} "; then
    echo -e "${RED}❌ 错误: Conda 环境 '${CONDA_ENV}' 不存在${NC}"
    echo -e "${YELLOW}请先创建环境:${NC}"
    echo -e "  conda env create -f environment.yml"
    exit 1
fi

echo -e "${GREEN}✓ Conda 环境存在${NC}"

# 激活 conda 环境
echo -e "\n${BLUE}[2/5] 激活 Conda 环境: ${CONDA_ENV}${NC}"
conda activate "${CONDA_ENV}"
echo -e "${GREEN}✓ 环境已激活${NC}"

# 检查 Python 和依赖
echo -e "\n${BLUE}[3/5] 检查 Python 环境...${NC}"
if ! python -c "import torch; import diffusers; import gradio" 2>/dev/null; then
    echo -e "${RED}❌ 错误: 缺少必要的 Python 包${NC}"
    echo -e "${YELLOW}请安装依赖:${NC}"
    echo -e "  pip install -r requirements.txt"
    exit 1
fi
echo -e "${GREEN}✓ Python 依赖检查通过${NC}"

# 检查 GPU
echo -e "\n${BLUE}[4/5] 检查 GPU...${NC}"
if ! nvidia-smi &> /dev/null; then
    echo -e "${RED}❌ 错误: NVIDIA GPU 未检测到${NC}"
    exit 1
fi

GPU_INFO=$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | head -1)
echo -e "${GREEN}✓ GPU 检测成功: ${GPU_INFO}${NC}"

# 检查模型文件
echo -e "\n${BLUE}[5/5] 检查模型文件...${NC}"
MODEL_DIR="${PROJECT_ROOT}/models/Z-Image-Turbo"
if [ ! -d "${MODEL_DIR}" ]; then
    echo -e "${YELLOW}⚠️  警告: 模型文件不存在${NC}"
    echo -e "${YELLOW}首次运行将自动从 ModelScope 下载模型（约 33 GB）${NC}"
    read -p "是否继续？(y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${RED}启动已取消${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ 模型文件已存在${NC}"
fi

# 启动服务
echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}🚀 启动 Z-Image-Turbo Web 服务...${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}端口: 7120${NC}"
echo -e "${BLUE}局域网访问: http://$(hostname -I | awk '{print $1}'):7120${NC}"
echo -e "${BLUE}日志文件: ${LOG_DIR}/z-image-turbo.log${NC}"
echo -e "${BLUE}========================================${NC}"

# 启动服务并记录 PID
nohup python "${WEB_APP}" > "${LOG_DIR}/z-image-turbo.log" 2>&1 &
PID=$!

# 保存 PID
echo "${PID}" > "${PID_FILE}"

# 等待服务启动
echo -e "\n${YELLOW}等待服务启动...${NC}"
sleep 5

# 检查进程是否还在运行
if ps -p "${PID}" > /dev/null 2>&1; then
    echo -e "${GREEN}✅ 服务启动成功！${NC}"
    echo -e "${GREEN}PID: ${PID}${NC}"
    echo -e "\n${BLUE}访问地址:${NC}"
    echo -e "  本地: ${GREEN}http://localhost:7120${NC}"
    echo -e "  局域网: ${GREEN}http://$(hostname -I | awk '{print $1}'):7120${NC}"
    echo -e "\n${YELLOW}提示:${NC}"
    echo -e "  - 查看日志: tail -f ${LOG_DIR}/z-image-turbo.log"
    echo -e "  - 停止服务: ./stop_z-image-turbo.sh"
else
    echo -e "${RED}❌ 服务启动失败${NC}"
    echo -e "${YELLOW}请查看日志: ${LOG_DIR}/z-image-turbo.log${NC}"
    rm -f "${PID_FILE}"
    exit 1
fi

echo -e "\n${BLUE}========================================${NC}"
