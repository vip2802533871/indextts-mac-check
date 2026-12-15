#!/bin/bash
# IndexTTS2 声音克隆 · macOS 启动器
SELF="$0"
case "$SELF" in /*) ;; *) SELF="$PWD/$SELF" ;; esac
# 若本文件是符号链接（例：桌面快捷方式），先解析到真实路径，保证能找到安装目录
while [ -L "$SELF" ]; do
  _LINK=$(readlink "$SELF")
  case "$_LINK" in /*) SELF="$_LINK" ;; *) SELF="$(dirname "$SELF")/$_LINK" ;; esac
done
cd "$(dirname "$SELF")" || exit 1
INSTALL_DIR="$(pwd)"
PORT="${INDEXTS_PORT:-7860}"

# Apple Silicon 上部分算子 MPS 后端不支持，自动回落到 CPU 计算
export PYTORCH_ENABLE_MPS_FALLBACK=1
export PYTHONUNBUFFERED=1
export TOKENIZERS_PARALLELISM=false

VPY="$INSTALL_DIR/.venv/bin/python"
if [ ! -x "$VPY" ]; then
  echo "没有找到运行环境（$VPY）。请先双击「一键安装.command」完成安装。"
  read -r -p "按回车键关闭…" _
  exit 1
fi

MODEL_DIR="$INSTALL_DIR/app/checkpoints_2"
if [ ! -f "$MODEL_DIR/gpt.pth" ] && [ ! -f "$MODEL_DIR/config.yaml" ]; then
  echo "第一次启动：需要先下载模型（约 8.3GB），下载期间窗口没有界面是正常的，请耐心等待……"
fi

echo "正在启动 IndexTTS2，服务就绪后会自动打开浏览器（首次可能 10 分钟以上）。"
echo "手动访问地址：http://127.0.0.1:$PORT"
echo "关闭本窗口或按 Control+C 即可退出程序。"
echo

# 后台轮询端口，就绪后自动打开浏览器
(
  for _ in $(seq 1 600); do
    if curl -s -m 2 -o /dev/null "http://127.0.0.1:$PORT"; then
      open "http://127.0.0.1:$PORT"
      break
    fi
    sleep 3
  done
) &

cd "$INSTALL_DIR/app" || exit 1
# --fp16：在 Apple Silicon 的 Metal（MPS）上开启半精度，显存/内存占用减半，实测可正常推理
"$VPY" webui.py --version 2 --model_dir ./checkpoints_2 --host 127.0.0.1 --port "$PORT" --fp16

echo
echo "程序已退出。如出现报错，请把上面的红色/报错文字发给我。"
read -r -p "按回车键关闭窗口…" _
