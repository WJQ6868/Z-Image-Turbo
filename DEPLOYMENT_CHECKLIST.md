# Z-Image-Turbo 部署检查清单

## ✅ 部署前检查

### 系统要求
- [ ] 操作系统: Linux (Ubuntu 20.04+)
- [ ] GPU: NVIDIA GPU with 16GB+ VRAM
- [ ] 内存: 32GB+ RAM
- [ ] 存储: 50GB+ 可用空间
- [ ] CUDA: 已安装并配置
- [ ] Conda: 已安装

### 当前系统配置（已验证）
- ✅ **GPU**: 2 x NVIDIA GeForce RTX 4090 (48GB VRAM)
- ✅ **内存**: 94 GB
- ✅ **存储**: 854 GB 可用
- ✅ **CUDA**: 已配置
- ✅ **Conda**: 版本 25.5.1

**结论**: ✅ 系统配置完全满足要求

---

## 📦 部署步骤检查清单

### 第一阶段：环境准备

- [ ] **1.1** 进入项目目录
  ```bash
  cd /home/bairuowei/Z-Image-Turbo
  ```

- [ ] **1.2** 验证目录结构
  ```bash
  ls -la
  # 应该看到: start_z-image-turbo.sh, stop_z-image-turbo.sh, README.md 等
  ```

- [ ] **1.3** 验证脚本可执行权限
  ```bash
  ls -l *.sh scripts/*.sh
  # 所有 .sh 文件应有 x 权限
  ```

### 第二阶段：Conda 环境配置

- [ ] **2.1** 运行环境配置脚本
  ```bash
  ./scripts/setup_environment.sh
  ```

- [ ] **2.2** 验证环境已创建
  ```bash
  conda env list | grep z-image-turbo
  # 应该显示 z-image-turbo 环境
  ```

- [ ] **2.3** 激活环境
  ```bash
  conda activate z-image-turbo
  ```

- [ ] **2.4** 验证 Python 版本
  ```bash
  python --version
  # 应该是 Python 3.10.x
  ```

- [ ] **2.5** 验证关键包
  ```bash
  python -c "import torch; print('PyTorch:', torch.__version__)"
  python -c "import diffusers; print('Diffusers:', diffusers.__version__)"
  python -c "import gradio; print('Gradio:', gradio.__version__)"
  python -c "import modelscope; print('ModelScope:', modelscope.__version__)"
  ```

- [ ] **2.6** 验证 CUDA 可用
  ```bash
  python -c "import torch; print('CUDA Available:', torch.cuda.is_available())"
  python -c "import torch; print('GPU Count:', torch.cuda.device_count())"
  python -c "import torch; print('GPU Name:', torch.cuda.get_device_name(0))"
  ```

### 第三阶段：模型下载

- [ ] **3.1** 运行模型下载脚本
  ```bash
  conda activate z-image-turbo
  python scripts/download_model.py
  ```
  ⏱️ **预计时间**: 10-30 分钟（取决于网络速度）

- [ ] **3.2** 验证模型文件
  ```bash
  ls -lh models/Z-Image-Turbo/
  # 应该看到: text_encoder/, transformer/, vae/, model_index.json 等
  ```

- [ ] **3.3** 检查模型大小
  ```bash
  du -sh models/Z-Image-Turbo/
  # 应该约 32-33 GB
  ```

- [ ] **3.4** 验证关键文件存在
  ```bash
  test -f models/Z-Image-Turbo/model_index.json && echo "✅ model_index.json"
  test -d models/Z-Image-Turbo/text_encoder && echo "✅ text_encoder/"
  test -d models/Z-Image-Turbo/transformer && echo "✅ transformer/"
  test -d models/Z-Image-Turbo/vae && echo "✅ vae/"
  ```

### 第四阶段：服务启动测试

- [ ] **4.1** 启动服务
  ```bash
  ./start_z-image-turbo.sh
  ```

- [ ] **4.2** 检查启动日志
  ```bash
  tail -n 50 logs/z-image-turbo.log
  # 查看是否有错误信息
  ```

- [ ] **4.3** 验证进程运行
  ```bash
  cat logs/z-image-turbo.pid
  ps aux | grep $(cat logs/z-image-turbo.pid)
  ```

- [ ] **4.4** 验证端口监听
  ```bash
  netstat -tuln | grep 7120
  # 或
  lsof -i:7120
  ```

- [ ] **4.5** 本地访问测试
  ```bash
  curl -I http://localhost:7120
  # 应该返回 HTTP 200
  ```

- [ ] **4.6** 浏览器访问测试
  - 打开浏览器访问: `http://localhost:7120`
  - 应该看到 Z-Image-Turbo 界面

### 第五阶段：局域网访问测试

- [ ] **5.1** 获取服务器 IP
  ```bash
  hostname -I
  # 记录第一个 IP 地址
  ```

- [ ] **5.2** 检查防火墙
  ```bash
  # Ubuntu/Debian
  sudo ufw status
  sudo ufw allow 7120/tcp
  
  # CentOS/RHEL
  sudo firewall-cmd --list-ports
  sudo firewall-cmd --add-port=7120/tcp --permanent
  sudo firewall-cmd --reload
  ```

- [ ] **5.3** 从其他设备访问
  - 在同一局域网的其他设备上访问: `http://<服务器IP>:7120`
  - 应该能看到 Web 界面

### 第六阶段：功能测试

- [ ] **6.1** 生成测试图像
  - 提示词: "一只可爱的小猫，坐在窗台上，阳光明媚"
  - 分辨率: 1024x1024
  - 推理步数: 9
  - 点击生成

- [ ] **6.2** 验证生成成功
  - 应该在 1-3 秒内看到生成的图像
  - 图像质量应该清晰

- [ ] **6.3** 检查输出文件
  ```bash
  ls -lh outputs/
  # 应该看到生成的 PNG 文件
  ```

- [ ] **6.4** 测试中文提示词
  - 提示词: "红色背景，金色大字'新年快乐'，传统中国风格"
  - 验证中文文字渲染是否准确

### 第七阶段：服务管理测试

- [ ] **7.1** 停止服务
  ```bash
  ./stop_z-image-turbo.sh
  ```

- [ ] **7.2** 验证服务已停止
  ```bash
  # PID 文件应该已删除
  test ! -f logs/z-image-turbo.pid && echo "✅ PID file cleaned"
  
  # 端口应该已释放
  ! lsof -i:7120 && echo "✅ Port released"
  ```

- [ ] **7.3** 重新启动服务
  ```bash
  ./start_z-image-turbo.sh
  ```

- [ ] **7.4** 验证服务恢复正常
  ```bash
  curl -I http://localhost:7120
  ```

---

## 📊 部署验证总结

### 环境验证
- [ ] Conda 环境 `z-image-turbo` 已创建
- [ ] Python 3.10 已安装
- [ ] PyTorch + CUDA 正常工作
- [ ] Diffusers 库已安装
- [ ] Gradio 库已安装
- [ ] ModelScope 库已安装

### 模型验证
- [ ] 模型文件已下载（约 32.9 GB）
- [ ] 关键组件完整（text_encoder, transformer, vae）
- [ ] model_index.json 存在

### 服务验证
- [ ] 服务可以正常启动
- [ ] 端口 7120 正常监听
- [ ] 本地访问正常（localhost:7120）
- [ ] 局域网访问正常（<IP>:7120）
- [ ] 防火墙规则已配置

### 功能验证
- [ ] 可以生成图像
- [ ] 生成速度正常（1-3 秒）
- [ ] 图像质量良好
- [ ] 中文提示词支持正常
- [ ] 输出文件正常保存

### 管理验证
- [ ] 启动脚本工作正常
- [ ] 停止脚本工作正常
- [ ] 日志文件正常记录
- [ ] PID 文件正常管理

---

## 🎯 最终检查

### 文档完整性
- [ ] README.md - 完整使用说明
- [ ] QUICK_START.md - 快速开始指南
- [ ] feasibility_analysis.md - 可行性分析
- [ ] DEPLOYMENT_CHECKLIST.md - 本检查清单
- [ ] .project_overview.txt - 项目总览

### 脚本完整性
- [ ] start_z-image-turbo.sh - 启动脚本
- [ ] stop_z-image-turbo.sh - 停止脚本
- [ ] scripts/setup_environment.sh - 环境配置
- [ ] scripts/download_model.py - 模型下载
- [ ] web_interface/app.py - Web 应用

### 配置文件完整性
- [ ] environment.yml - Conda 环境配置
- [ ] requirements.txt - Python 依赖列表

---

## ✅ 部署完成确认

当所有上述检查项都标记为 ✅ 时，部署即告完成！

### 下一步操作

1. **日常使用**:
   ```bash
   ./start_z-image-turbo.sh  # 启动
   ./stop_z-image-turbo.sh   # 停止
   ```

2. **查看日志**:
   ```bash
   tail -f logs/z-image-turbo.log
   ```

3. **访问界面**:
   - 本地: http://localhost:7120
   - 局域网: http://<IP>:7120

4. **阅读文档**:
   - 完整文档: `README.md`
   - 快速开始: `QUICK_START.md`

---

## 🆘 遇到问题？

如果检查过程中遇到问题，请参考：

1. **README.md** - 故障排查章节
2. **日志文件** - `logs/z-image-turbo.log`
3. **官方资源**:
   - GitHub: https://github.com/Tongyi-MAI/Z-Image
   - ModelScope: https://modelscope.cn/models/Tongyi-MAI/Z-Image-Turbo

---

**检查清单版本**: 1.0.0  
**最后更新**: 2024-11-28  
**维护者**: Auto-generated

---

## 📝 部署记录

- **部署日期**: ___________
- **部署人员**: ___________
- **服务器 IP**: ___________
- **验证人员**: ___________
- **验证日期**: ___________

**备注**:
___________________________________________________________________________
___________________________________________________________________________
___________________________________________________________________________
