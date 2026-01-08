# Z-Image-Turbo 快速开始指南

## 🚀 三步快速部署

### 步骤 1: 配置环境（首次运行）

```bash
cd /home/bairuowei/Z-Image-Turbo
./scripts/setup_environment.sh
```

这个脚本会自动：
- ✅ 创建独立的 conda 环境 `z-image-turbo`
- ✅ 安装所有必要的依赖包
- ✅ 验证 CUDA 和 GPU 配置

**预计时间**: 5-10 分钟

---

### 步骤 2: 下载模型（首次运行）

```bash
conda activate z-image-turbo
python scripts/download_model.py
```

**注意**: 
- 模型大小约 32.9 GB
- 下载时间取决于网络速度（通常 10-30 分钟）
- 模型仅需下载一次

---

### 步骤 3: 启动服务

```bash
./start_z-image-turbo.sh
```

服务启动后，访问：
- **本地**: http://localhost:7120
- **局域网**: http://<你的IP>:7120

---

## 🎨 快速测试

启动服务后，在 Web 界面中：

1. **输入提示词**:
   ```
   一位身穿红色汉服的年轻女子，精致的妆容，手持折扇，
   柔和的户外夜景背景，高清摄影，电影级光照
   ```

2. **使用默认参数**（无需修改）

3. **点击"生成图像"按钮**

4. **等待 1-3 秒**，即可看到生成的图像！

---

## ⏹️ 停止服务

```bash
./stop_z-image-turbo.sh
```

---

## 📊 系统要求检查

在部署前，确认系统满足要求：

```bash
# 检查 GPU
nvidia-smi

# 检查存储空间
df -h /home/bairuowei

# 检查 conda
conda --version
```

**最低要求**:
- GPU: NVIDIA GPU 16GB+ VRAM
- 存储: 50GB+ 可用空间
- 内存: 32GB+

**当前配置**:
- ✅ GPU: 2x RTX 4090 (48GB)
- ✅ 存储: 854GB 可用
- ✅ 内存: 94GB

---

## 🆘 遇到问题？

### 环境创建失败
```bash
# 删除环境重试
conda env remove -n z-image-turbo
./scripts/setup_environment.sh
```

### 模型下载失败
```bash
# 使用镜像源
export HF_ENDPOINT=https://hf-mirror.com
python scripts/download_model.py
```

### 服务无法启动
```bash
# 查看日志
tail -f logs/z-image-turbo.log

# 检查端口占用
lsof -ti:7120
```

### 显存不足
- 降低生成分辨率到 512x512 或 768x768
- 关闭其他占用 GPU 的程序

---

## 📖 更多信息

详细文档请参考：
- **完整文档**: [README.md](README.md)
- **可行性分析**: [feasibility_analysis.md](feasibility_analysis.md)

---

## 💡 使用提示

### 最佳实践

1. **提示词要详细**: 包含场景、人物、风格、光照等细节
2. **使用推荐参数**: 
   - 分辨率: 1024x1024
   - 推理步数: 8-9
   - 引导强度: 0.0
3. **种子值控制**: 相同种子+参数=相似结果
4. **中文支持**: 直接使用中文描述

### 示例提示词

**照片写实风格**:
```
专业摄影作品，一位穿着现代商务装的亚洲女性，
站在落地窗前，城市夜景背景，柔和的室内光照，
高清细节，电影级色调
```

**中文文字渲染**:
```
红色渐变背景，中央有金色大字"恭喜发财"，
周围装饰着传统中国元素，灯笼和烟花，
节日氛围，高清海报设计
```

**艺术创作风格**:
```
油画风格，一个宁静的湖泊，倒映着远山和晚霞，
前景有几棵柳树，印象派笔触，温暖色调
```

---

**准备好了吗？开始你的 Z-Image-Turbo 之旅吧！** 🚀
