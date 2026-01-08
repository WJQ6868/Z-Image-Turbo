#!/usr/bin/env python3
"""
Z-Image-Turbo 模型下载脚本
使用 ModelScope 下载模型文件
"""

import os
import sys
from pathlib import Path

def download_model():
    """下载 Z-Image-Turbo 模型"""
    try:
        from modelscope.hub.snapshot_download import snapshot_download
        
        # 设置模型保存路径
        project_root = Path(__file__).parent.parent
        model_dir = project_root / "models" / "Z-Image-Turbo"
        cache_dir = project_root / "cache"
        
        # 创建目录
        model_dir.parent.mkdir(parents=True, exist_ok=True)
        cache_dir.mkdir(parents=True, exist_ok=True)
        
        print("=" * 60)
        print("Z-Image-Turbo 模型下载")
        print("=" * 60)
        print(f"模型 ID: Tongyi-MAI/Z-Image-Turbo")
        print(f"保存路径: {model_dir}")
        print(f"缓存路径: {cache_dir}")
        print("=" * 60)
        
        # 检查模型是否已存在
        if model_dir.exists() and any(model_dir.iterdir()):
            print(f"\n⚠️  警告: 模型目录已存在且不为空: {model_dir}")
            response = input("是否继续下载？(y/n): ")
            if response.lower() != 'y':
                print("下载已取消")
                return False
        
        print("\n开始下载模型...")
        print("提示: 模型大小约 32.9 GB，下载时间取决于网络速度")
        print("-" * 60)
        
        # 下载模型
        model_path = snapshot_download(
            'Tongyi-MAI/Z-Image-Turbo',
            cache_dir=str(cache_dir),
            local_dir=str(model_dir),
            revision='master'
        )
        
        print("-" * 60)
        print(f"\n✅ 模型下载成功！")
        print(f"模型路径: {model_path}")
        
        # 检查关键文件
        print("\n检查模型文件...")
        key_files = [
            "model_index.json",
            "text_encoder",
            "transformer",
            "vae"
        ]
        
        all_exists = True
        for file in key_files:
            file_path = model_dir / file
            if file_path.exists():
                print(f"  ✓ {file}")
            else:
                print(f"  ✗ {file} (未找到)")
                all_exists = False
        
        if all_exists:
            print("\n✅ 所有关键文件检查通过！")
            print("\n下一步: 运行 './start_z-image-turbo.sh' 启动服务")
            return True
        else:
            print("\n⚠️  警告: 部分文件缺失，可能需要重新下载")
            return False
            
    except ImportError:
        print("\n❌ 错误: modelscope 未安装")
        print("请先激活 conda 环境并安装依赖:")
        print("  conda activate z-image-turbo")
        print("  pip install modelscope")
        return False
        
    except Exception as e:
        print(f"\n❌ 下载失败: {e}")
        import traceback
        traceback.print_exc()
        return False

def main():
    """主函数"""
    success = download_model()
    sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()
