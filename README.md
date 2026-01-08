# Z-Image-Turbo 本地部署使用说明

## 📋 目录
- [项目概述](#项目概述)
- [系统要求](#系统要求)
- [目录结构](#目录结构)
- [安装部署](#安装部署)
- [启动服务](#启动服务)
- [停止服务](#停止服务)
- [使用指南](#使用指南)
- [故障排查](#故障排查)
- [性能优化](#性能优化)
- [常见问题](#常见问题)

---

## 📖 项目概述

**Z-Image-Turbo** 是通义实验室开发的高效图像生成基础模型，具有以下特性：

- ⚡️ **高效推理**: 仅需 8 步即可生成高质量图像，亚秒级推理速度
- 🎨 **照片级写实**: 卓越的照片写实质量和美学表现
- 📖 **双语支持**: 精准的中英文双语文本渲染
- 🧠 **6B 参数**: 60 亿参数的 Diffusion Transformer 架构
- 💾 **显存友好**: 仅需 16GB VRAM，可在消费级 GPU 上运行

### 部署信息
- **部署路径**: `/home/bairuowei/Z-Image-Turbo/`
- **Web 端口**: `7120`
- **Conda 环境**: `z-image-turbo`
- **开源协议**: Apache License 2.0

---

## 💻 系统要求

### 硬件要求
| 组件 | 最低要求 | 推荐配置 | 当前配置 |
|------|---------|---------|---------|
| GPU | NVIDIA GPU 16GB VRAM | RTX 4090 48GB | ✅ 2x RTX 4090 48GB |
| 内存 | 32GB | 64GB+ | ✅ 94GB |
| 存储 | 50GB | 100GB+ | ✅ 854GB 可用 |
| CUDA | 11.7+ | 12.0+ | ✅ 已安装 |

### 软件要求
- **操作系统**: Linux (Ubuntu 20.04+)
- **Python**: 3.10+
- **Conda**: 已安装
- **CUDA**: 已配置

---

## 📁 目录结构

```
/home/bairuowei/Z-Image-Turbo/
├── models/                          # 模型文件目录
│   └── Z-Image-Turbo/              # Z-Image-Turbo 模型
├── scripts/                         # 工具脚本
│   └── download_model.py           # 模型下载脚本
├── web_interface/                   # Web 界面
│   └── app.py                      # Gradio 应用主程序
├── logs/                           # 日志文件
│   ├── z-image-turbo.log          # 运行日志
│   └── z-image-turbo.pid          # 进程 PID
├── cache/                          # 缓存目录
├── outputs/                        # 生成图像输出目录
├── environment.yml                 # Conda 环境配置
├── requirements.txt                # Python 依赖
├── start_z-image-turbo.sh         # 启动脚本
├── stop_z-image-turbo.sh          # 停止脚本
├── feasibility_analysis.md        # 可行性分析报告
└── README.md                      # 本文档
```

---

## 🚀 安装部署

### 步骤 1: 创建 Conda 环境

```bash
# 进入项目目录
cd /home/bairuowei/Z-Image-Turbo

# 创建并激活 conda 环境
conda env create -f environment.yml
conda activate z-image-turbo
```

**或者使用 pip 安装：**

```bash
# 创建新环境
conda create -n z-image-turbo python=3.10 -y
conda activate z-image-turbo

# 安装依赖
pip install -r requirements.txt
```

### 步骤 2: 下载模型文件

**方式一：使用下载脚本（推荐）**

```bash
conda activate z-image-turbo
python scripts/download_model.py
```

**方式二：手动下载**

```bash
pip install modelscope
modelscope download --model 'Tongyi-MAI/Z-Image-Turbo' --local_dir './models/Z-Image-Turbo'
```

> ⚠️ **注意**: 模型大小约 32.9 GB，下载时间取决于网络速度

### 步骤 3: 验证安装

```bash
# 检查 Python 包
python -c "import torch; import diffusers; import gradio; print('✅ 依赖检查通过')"

# 检查 GPU
nvidia-smi

# 检查模型文件
ls -lh models/Z-Image-Turbo/
```

---

## ▶️ 启动服务

### 快速启动

```bash
cd /home/bairuowei/Z-Image-Turbo
./start_z-image-turbo.sh
```

### 启动过程说明

启动脚本会自动执行以下检查：
1. ✅ 检查 Conda 环境是否存在
2. ✅ 激活 `z-image-turbo` 环境
3. ✅ 检查 Python 依赖
4. ✅ 检查 GPU 可用性
5. ✅ 检查模型文件
6. 🚀 启动 Web 服务（端口 7120）

### 启动成功标志

```
✅ 服务启动成功！
PID: 12345

访问地址:
  本地: http://localhost:7120
  局域网: http://192.168.1.100:7120

提示:
  - 查看日志: tail -f logs/z-image-turbo.log
  - 停止服务: ./stop_z-image-turbo.sh
```

### 访问 Web 界面

- **本地访问**: `http://localhost:7120`
- **局域网访问**: `http://<服务器IP>:7120`
  - 将 `<服务器IP>` 替换为实际 IP 地址
  - 可通过 `hostname -I` 查看服务器 IP

---

## ⏹️ 停止服务

### 优雅停止

```bash
cd /home/bairuowei/Z-Image-Turbo
./stop_z-image-turbo.sh
```

### 强制停止

如果优雅停止失败，脚本会自动尝试强制终止：

```bash
# 脚本会自动处理，或手动强制停止：
kill -9 $(cat logs/z-image-turbo.pid)
```

---

## 📘 使用指南

### Web 界面功能

#### 1. 提示词输入
- **正向提示词**: 详细描述想要生成的图像内容
- **负向提示词**: 描述不希望出现的元素（可选）

**示例提示词**:
```
一位身穿红色汉服的年轻女子，精致的妆容，额头上有红色花纹图案。
高耸的发髻，金色凤凰头饰，红色花朵和珠子点缀。
手持圆形折扇，扇面绘有仕女、树木和飞鸟。
柔和的户外夜景背景，远处有模糊的彩色灯光。
```

#### 2. 参数设置

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| 宽度/高度 | 1024x1024 | 支持 512-2048，需要足够显存 |
| 推理步数 | 8-9 | 更多步数不一定提升质量 |
| 引导强度 | 0.0 | Turbo 模型推荐 0.0 |
| 种子值 | 任意整数 | 相同种子生成相似图像 |

#### 3. 生成流程

1. 输入提示词
2. 调整参数（使用默认值即可获得良好效果）
3. 点击"🎨 生成图像"按钮
4. 等待生成（通常 1-3 秒）
5. 查看结果和生成信息

#### 4. 输出管理

- 生成的图像自动保存到 `outputs/` 目录
- 文件命名格式: `generated_YYYYMMDD_HHMMSS_<seed>.png`
- 可在生成信息中查看保存路径

---

## 🔧 故障排查

### 问题 1: 启动脚本报错 "conda 未找到"

**原因**: Conda 未在 PATH 中或未正确安装

**解决**:
```bash
# 初始化 conda
source ~/anaconda3/etc/profile.d/conda.sh
# 或
source ~/miniconda3/etc/profile.d/conda.sh

# 重新运行启动脚本
./start_z-image-turbo.sh
```

### 问题 2: 显存不足 (CUDA Out of Memory)

**解决方案**:

1. **降低分辨率**:
   ```python
   # 在 Web 界面中设置
   宽度: 512 或 768
   高度: 512 或 768
   ```

2. **启用 CPU Offloading**:
   ```python
   # 修改 web_interface/app.py
   pipe.enable_model_cpu_offload()
   ```

3. **关闭其他占用 GPU 的程序**:
   ```bash
   nvidia-smi  # 查看 GPU 使用情况
   ```

### 问题 3: 端口 7120 被占用

**解决**:
```bash
# 查找占用端口的进程
lsof -ti:7120

# 停止该进程
kill -9 $(lsof -ti:7120)

# 或修改端口（编辑 web_interface/app.py）
demo.launch(server_port=7121)  # 改为其他端口
```

### 问题 4: 模型下载失败

**解决**:

1. **检查网络连接**:
   ```bash
   ping modelscope.cn
   ```

2. **使用镜像源**:
   ```bash
   export HF_ENDPOINT=https://hf-mirror.com
   ```

3. **手动下载**:
   - 访问 [ModelScope](https://modelscope.cn/models/Tongyi-MAI/Z-Image-Turbo)
   - 下载文件到 `models/Z-Image-Turbo/`

### 问题 5: 局域网无法访问

**检查防火墙**:
```bash
# Ubuntu/Debian
sudo ufw allow 7120/tcp

# CentOS/RHEL
sudo firewall-cmd --add-port=7120/tcp --permanent
sudo firewall-cmd --reload
```

**检查监听地址**:
```bash
# 确认服务监听在 0.0.0.0
netstat -tuln | grep 7120
```

---

## ⚡ 性能优化

### 1. 启用 Flash Attention

在 `web_interface/app.py` 中已默认尝试启用：
```python
pipe.transformer.set_attention_backend("flash")
```

如果支持 Flash Attention 3:
```python
pipe.transformer.set_attention_backend("_flash_3")
```

### 2. 模型编译

首次运行较慢，后续推理会加速：
```python
# 在 load_model() 函数中添加
pipe.transformer.compile()
```

### 3. 混合精度

已默认使用 `bfloat16`:
```python
torch_dtype=torch.bfloat16
```

### 4. 批量生成

修改 Web 界面支持批量生成多张图像：
```python
num_images_per_prompt=4  # 一次生成 4 张
```

---

## ❓ 常见问题

### Q1: 生成的图像质量不理想？

**A**: 尝试以下方法：
- 使用更详细的提示词
- 增加推理步数到 12-15（虽然 8-9 步已足够）
- 尝试不同的种子值
- 使用负面提示词排除不需要的元素

### Q2: 生成速度慢？

**A**: 
- 检查是否使用了正确的数据类型（bfloat16）
- 确认 GPU 未被其他程序占用
- 尝试启用模型编译和 Flash Attention
- RTX 4090 应该在 1-3 秒内完成生成

### Q3: 如何生成中文文字？

**A**: 直接在提示词中描述需要的中文文字：
```
一个红色背景的海报，中间有白色大字"新年快乐"
```

### Q4: 可以修改默认参数吗？

**A**: 可以修改 `web_interface/app.py` 中的默认值：
```python
num_inference_steps = gr.Slider(
    value=9,  # 修改默认推理步数
    ...
)
```

### Q5: 如何重置环境？

**A**:
```bash
# 停止服务
./stop_z-image-turbo.sh

# 删除 conda 环境
conda deactivate
conda env remove -n z-image-turbo

# 重新安装
conda env create -f environment.yml
```

---

## 📞 技术支持

### 官方资源
- **GitHub**: https://github.com/Tongyi-MAI/Z-Image
- **ModelScope**: https://modelscope.cn/models/Tongyi-MAI/Z-Image-Turbo
- **论文**: https://arxiv.org/abs/2511.13649

### 日志查看
```bash
# 实时查看日志
tail -f logs/z-image-turbo.log

# 查看完整日志
cat logs/z-image-turbo.log

# 搜索错误
grep -i error logs/z-image-turbo.log
```

### 系统信息
```bash
# GPU 信息
nvidia-smi

# 显存使用
watch -n 1 nvidia-smi

# 环境信息
conda list | grep torch
```

---

## 📝 更新日志

### Version 1.0.0 (2024-11-28)
- ✅ 初始部署完成
- ✅ 可行性分析通过
- ✅ Conda 环境隔离配置
- ✅ Gradio Web 界面（端口 7120）
- ✅ 局域网访问支持
- ✅ 启动/停止脚本
- ✅ 完整使用文档

---

## 📄 许可证

本项目基于 **Apache License 2.0** 开源协议。

Z-Image-Turbo 模型由通义实验室开发并开源。

---

## 🙏 致谢

感谢通义实验室 (Tongyi-MAI) 开源 Z-Image-Turbo 模型！

---

**文档版本**: 1.0.0  
**最后更新**: 2024-11-28  
**维护者**: Auto-generated
