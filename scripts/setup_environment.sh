#!/bin/bash

###############################################################################
# Z-Image-Turbo 环境配置脚本
# 用途: 一键创建 conda 环境并安装所有依赖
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
PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
ENV_NAME="z-image-turbo"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Z-Image-Turbo 环境配置脚本${NC}"
echo -e "${BLUE}========================================${NC}"

# 检查 conda
echo -e "\n${BLUE}[1/6] 检查 Conda...${NC}"
if ! command -v conda &> /dev/null; then
    echo -e "${RED}❌ 错误: conda 未找到${NC}"
    echo -e "${YELLOW}请先安装 Anaconda 或 Miniconda${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Conda 已安装: $(conda --version)${NC}"

# 初始化 conda
CONDA_BASE=$(conda info --base)
source "${CONDA_BASE}/etc/profile.d/conda.sh"

# 检查环境是否已存在
echo -e "\n${BLUE}[2/6] 检查环境状态...${NC}"
if conda env list | grep -q "^${ENV_NAME} "; then
    echo -e "${YELLOW}⚠️  警告: 环境 '${ENV_NAME}' 已存在${NC}"
    read -p "是否删除并重新创建？(y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}删除现有环境...${NC}"
        conda env remove -n "${ENV_NAME}" -y
        echo -e "${GREEN}✓ 环境已删除${NC}"
    else
        echo -e "${YELLOW}保留现有环境，跳过创建步骤${NC}"
        conda activate "${ENV_NAME}"
        echo -e "${GREEN}✓ 环境已激活${NC}"
        exit 0
    fi
fi

# 创建 conda 环境
echo -e "\n${BLUE}[3/6] 创建 Conda 环境...${NC}"
echo -e "${YELLOW}这可能需要几分钟时间...${NC}"

if [ -f "${PROJECT_ROOT}/environment.yml" ]; then
    echo -e "${BLUE}使用 environment.yml 创建环境...${NC}"
    conda env create -f "${PROJECT_ROOT}/environment.yml"
else
    echo -e "${BLUE}手动创建环境...${NC}"
    conda create -n "${ENV_NAME}" python=3.10 -y
fi

echo -e "${GREEN}✓ Conda 环境创建完成${NC}"

# 激活环境
echo -e "\n${BLUE}[4/6] 激活环境...${NC}"
conda activate "${ENV_NAME}"
echo -e "${GREEN}✓ 环境已激活: ${ENV_NAME}${NC}"

# 安装 PyTorch（如果尚未安装）
echo -e "\n${BLUE}[5/6] 检查并安装依赖...${NC}"
if ! python -c "import torch" 2>/dev/null; then
    echo -e "${YELLOW}安装 PyTorch...${NC}"
    conda install pytorch torchvision torchaudio pytorch-cuda=12.1 -c pytorch -c nvidia -y
    echo -e "${GREEN}✓ PyTorch 安装完成${NC}"
else
    echo -e "${GREEN}✓ PyTorch 已安装${NC}"
fi

# 安装其他依赖
if [ -f "${PROJECT_ROOT}/requirements.txt" ]; then
    echo -e "${YELLOW}安装 Python 依赖包...${NC}"
    pip install -r "${PROJECT_ROOT}/requirements.txt"
    echo -e "${GREEN}✓ Python 依赖安装完成${NC}"
fi

# 验证安装
echo -e "\n${BLUE}[6/6] 验证安装...${NC}"

# 检查关键包
REQUIRED_PACKAGES=("torch" "diffusers" "transformers" "gradio" "modelscope")
ALL_OK=true

for package in "${REQUIRED_PACKAGES[@]}"; do
    if python -c "import ${package}" 2>/dev/null; then
        VERSION=$(python -c "import ${package}; print(${package}.__version__)" 2>/dev/null || echo "未知")
        echo -e "${GREEN}  ✓ ${package} (${VERSION})${NC}"
    else
        echo -e "${RED}  ✗ ${package} (未安装)${NC}"
        ALL_OK=false
    fi
done

# 检查 CUDA
echo -e "\n${BLUE}检查 CUDA 支持...${NC}"
if python -c "import torch; print(torch.cuda.is_available())" 2>/dev/null | grep -q "True"; then
    CUDA_VERSION=$(python -c "import torch; print(torch.version.cuda)" 2>/dev/null)
    GPU_NAME=$(python -c "import torch; print(torch.cuda.get_device_name(0))" 2>/dev/null)
    echo -e "${GREEN}✓ CUDA 可用 (版本: ${CUDA_VERSION})${NC}"
    echo -e "${GREEN}✓ GPU: ${GPU_NAME}${NC}"
else
    echo -e "${RED}✗ CUDA 不可用${NC}"
    ALL_OK=false
fi

# 总结
echo -e "\n${BLUE}========================================${NC}"
if [ "$ALL_OK" = true ]; then
    echo -e "${GREEN}✅ 环境配置完成！${NC}"
    echo -e "\n${YELLOW}下一步操作:${NC}"
    echo -e "  1. 下载模型: ${BLUE}python scripts/download_model.py${NC}"
    echo -e "  2. 启动服务: ${BLUE}./start_z-image-turbo.sh${NC}"
    echo -e "\n${YELLOW}激活环境:${NC}"
    echo -e "  ${BLUE}conda activate ${ENV_NAME}${NC}"
else
    echo -e "${RED}⚠️  环境配置存在问题${NC}"
    echo -e "${YELLOW}请检查上述错误信息并重试${NC}"
fi
echo -e "${BLUE}========================================${NC}"
