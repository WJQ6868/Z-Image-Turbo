#!/usr/bin/env python3
"""
Z-Image-Turbo Gradio Web Interface
端口: 7120
支持局域网访问
"""

import os
import sys
import torch
import gradio as gr
from PIL import Image
from datetime import datetime
import logging

# 设置日志
log_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "logs")
os.makedirs(log_dir, exist_ok=True)
log_file = os.path.join(log_dir, f"web_interface_{datetime.now().strftime('%Y%m%d')}.log")

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler(log_file),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# 模型路径
MODEL_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), "models", "Z-Image-Turbo")
CACHE_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "cache")

# 全局变量存储管道
pipe = None

def load_model():
    """加载 Z-Image-Turbo 模型"""
    global pipe
    
    if pipe is not None:
        logger.info("模型已加载，跳过重复加载")
        return True
    
    try:
        logger.info("开始加载 Z-Image-Turbo 模型...")
        from diffusers import ZImagePipeline
        
        # 检查模型是否存在
        if not os.path.exists(MODEL_PATH):
            logger.warning(f"本地模型不存在，将从 ModelScope 下载到: {MODEL_PATH}")
            model_id = "Tongyi-MAI/Z-Image-Turbo"
        else:
            logger.info(f"使用本地模型: {MODEL_PATH}")
            model_id = MODEL_PATH
        
        # 加载模型
        pipe = ZImagePipeline.from_pretrained(
            model_id,
            torch_dtype=torch.bfloat16,
            low_cpu_mem_usage=False,
            cache_dir=CACHE_DIR
        )
        
        # 移动到 GPU
        pipe.to("cuda")
        logger.info("模型成功加载到 GPU")
        
        # 可选：启用 Flash Attention（如果支持）
        try:
            pipe.transformer.set_attention_backend("flash")
            logger.info("Flash Attention 已启用")
        except Exception as e:
            logger.warning(f"Flash Attention 启用失败: {e}")
        
        return True
        
    except Exception as e:
        logger.error(f"模型加载失败: {e}", exc_info=True)
        return False

def generate_image(
    prompt,
    negative_prompt,
    height,
    width,
    num_inference_steps,
    guidance_scale,
    seed,
    use_random_seed
):
    """生成图像"""
    global pipe
    
    if pipe is None:
        return None, "错误：模型未加载，请先加载模型"
    
    try:
        # 处理随机种子
        if use_random_seed:
            seed = torch.randint(0, 2**32 - 1, (1,)).item()
        
        generator = torch.Generator("cuda").manual_seed(seed)
        
        logger.info(f"开始生成图像 - Prompt: {prompt[:50]}... | Steps: {num_inference_steps} | Seed: {seed}")
        
        # 生成图像
        result = pipe(
            prompt=prompt,
            negative_prompt=negative_prompt if negative_prompt else None,
            height=height,
            width=width,
            num_inference_steps=num_inference_steps,
            guidance_scale=guidance_scale,
            generator=generator,
        )
        
        image = result.images[0]
        
        # 保存图像
        output_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "outputs")
        os.makedirs(output_dir, exist_ok=True)
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        output_path = os.path.join(output_dir, f"generated_{timestamp}_{seed}.png")
        image.save(output_path)
        
        info = f"✅ 图像生成成功！\n种子值: {seed}\n分辨率: {width}x{height}\n推理步数: {num_inference_steps}\n保存路径: {output_path}"
        logger.info(f"图像生成成功 - Seed: {seed}")
        
        return image, info
        
    except Exception as e:
        error_msg = f"❌ 图像生成失败: {str(e)}"
        logger.error(error_msg, exc_info=True)
        return None, error_msg

def create_interface():
    """创建 Gradio 界面"""
    
    with gr.Blocks(title="Z-Image-Turbo 图像生成") as demo:
        gr.Markdown(
            """
            # ⚡️ Z-Image-Turbo 图像生成系统
            
            **通义造相 - 高效图像生成基础模型**
            
            - 🚀 6B 参数，8步推理
            - 🎨 支持中英文双语文本渲染
            - 📸 卓越的照片级写实质量
            - ⚡️ 亚秒级推理速度（RTX 4090）
            """
        )
        
        with gr.Row():
            with gr.Column(scale=1):
                gr.Markdown("## 🎨 生成参数")
                
                prompt = gr.Textbox(
                    label="提示词（中文/英文）",
                    placeholder="描述你想生成的图像...\n例如: 一位身穿红色汉服的年轻女子，精致的妆容，手持折扇",
                    lines=5
                )
                
                negative_prompt = gr.Textbox(
                    label="负面提示词（可选）",
                    placeholder="不希望出现的元素...",
                    lines=2
                )
                
                with gr.Row():
                    width = gr.Slider(
                        label="宽度",
                        minimum=512,
                        maximum=2048,
                        step=64,
                        value=1024
                    )
                    height = gr.Slider(
                        label="高度",
                        minimum=512,
                        maximum=2048,
                        step=64,
                        value=1024
                    )
                
                num_inference_steps = gr.Slider(
                    label="推理步数",
                    minimum=4,
                    maximum=50,
                    step=1,
                    value=9,
                    info="推荐 8-9 步，更多步数不一定提升质量"
                )
                
                guidance_scale = gr.Slider(
                    label="引导强度",
                    minimum=0.0,
                    maximum=10.0,
                    step=0.5,
                    value=0.0,
                    info="Turbo 模型推荐使用 0.0"
                )
                
                with gr.Row():
                    use_random_seed = gr.Checkbox(
                        label="使用随机种子",
                        value=True
                    )
                    seed = gr.Number(
                        label="种子值",
                        value=42,
                        precision=0
                    )
                
                generate_btn = gr.Button("🎨 生成图像", variant="primary", size="lg")
                
            with gr.Column(scale=1):
                gr.Markdown("## 🖼️ 生成结果")
                
                output_image = gr.Image(
                    label="生成的图像",
                    type="pil",
                    height=600
                )
                
                output_info = gr.Textbox(
                    label="生成信息",
                    lines=8,
                    max_lines=10
                )
        
        gr.Markdown(
            """
            ## 📝 使用提示
            
            1. **提示词编写**: 尽量详细描述场景、人物、风格、光照等细节
            2. **推理步数**: 8-9 步即可获得高质量结果
            3. **分辨率**: 推荐 1024x1024，更高分辨率需要更多显存
            4. **种子值**: 相同种子和参数会生成相似的图像
            
            ## 📊 系统信息
            
            - **模型**: Z-Image-Turbo (6B 参数)
            - **GPU**: 2 x NVIDIA RTX 4090
            - **端口**: 7120
            - **开源协议**: Apache License 2.0
            """
        )
        
        # 绑定生成按钮
        generate_btn.click(
            fn=generate_image,
            inputs=[
                prompt,
                negative_prompt,
                height,
                width,
                num_inference_steps,
                guidance_scale,
                seed,
                use_random_seed
            ],
            outputs=[output_image, output_info]
        )
    
    return demo

def main():
    """主函数"""
    logger.info("=" * 60)
    logger.info("Z-Image-Turbo Web Interface 启动中...")
    logger.info("=" * 60)
    
    # 加载模型
    logger.info("正在加载模型...")
    if not load_model():
        logger.error("模型加载失败，退出程序")
        sys.exit(1)
    
    # 创建界面
    logger.info("创建 Web 界面...")
    demo = create_interface()
    
    # 启动服务
    logger.info("启动 Gradio 服务...")
    logger.info(f"监听地址: 0.0.0.0:7120")
    logger.info(f"局域网访问: http://<your-ip>:7120")
    
    demo.launch(
        server_name="0.0.0.0",  # 允许局域网访问
        server_port=7120,
        share=False,
        show_error=True
    )

if __name__ == "__main__":
    main()
