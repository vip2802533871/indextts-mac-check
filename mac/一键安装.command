#!/bin/bash
# ============================================================
#  IndexTTS2 声音克隆 · macOS 一键安装程序
#  为什么 Mac 版和 Windows 版形式不同：
#  Windows 便携版里的 python.exe / dll / cu126 的 torch 都是 Windows 专用
#  二进制，macOS 上无法运行。因此 Mac 版改为在 Mac 上原地搭建环境：
#  随包附带官方 CPython 3.11 运行时（免装 Python、免管理员密码），
#  依赖从 PyPI 安装 macOS 版，模型在第一次启动时自动下载。
# ============================================================
set -u
SELF="$0"
case "$SELF" in /*) ;; *) SELF="$PWD/$SELF" ;; esac
# 若本文件是符号链接（例：桌面快捷方式），先解析到真实路径，保证能找到安装目录
while [ -L "$SELF" ]; do
  _LINK=$(readlink "$SELF")
  case "$_LINK" in /*) SELF="$_LINK" ;; *) SELF="$(dirname "$SELF")/$_LINK" ;; esac
done
cd "$(dirname "$SELF")" || exit 1
PKG_DIR="$(pwd)"
INSTALL_DIR="${INDEXTS_HOME:-$HOME/IndexTTS2}"
PORT="${INDEXTS_PORT:-7860}"
ARCH="$(uname -m)"

say()  { printf "\n\033[1;36m%s\033[0m\n" "$*"; }
ok()   { printf "\033[1;32m%s\033[0m\n" "$*"; }
warn() { printf "\033[1;33m%s\033[0m\n" "$*"; }
err()  { printf "\033[1;31m%s\033[0m\n" "$*"; }
die()  { err "$*"; echo; read -r -p "按回车键关闭窗口…" _; exit 1; }

say "IndexTTS2 声音克隆 · macOS 安装程序"
echo "系统版本 : $(sw_vers -productName 2>/dev/null || echo macOS) $(sw_vers -productVersion 2>/dev/null)"
echo "CPU 架构 : $ARCH"
echo "安装位置 : $INSTALL_DIR"
echo "（想换位置：在终端里先设置 INDEXTS_HOME 环境变量，再运行本文件）"

# ---------- 1. 环境预检 ----------
FREE_GB=$(df -g "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')
if [ -n "${FREE_GB:-}" ] && [ "$FREE_GB" -lt 20 ] 2>/dev/null; then
  warn "磁盘剩余约 ${FREE_GB}GB，安装依赖 + 模型需要约 18~20GB，空间可能不够。"
fi
if [ ! -d "$HOME/Desktop" ]; then
  warn "没有找到桌面目录，安装后请直接用安装目录里的启动器。"
fi

mkdir -p "$INSTALL_DIR" || die "无法创建目录 $INSTALL_DIR（可换位置重试）"
if [ -d "$INSTALL_DIR/app" ]; then
  warn "检测到已安装过：$INSTALL_DIR/app"
  read -r -p "是否覆盖程序文件（已下载的模型和已生成的音频会保留）？[y/N] " ans
  case "$ans" in y|Y) ;; *) say "已取消，未做任何修改。"; exit 0;; esac
fi

# ---------- 2. Python 运行时 ----------
PY=""
BUNDLED="$PKG_DIR/runtime/cpython-$ARCH.tar.gz"
if [ -f "$BUNDLED" ]; then
  say "解压随包内置的 Python 3.11 运行时（免安装 Python、免管理员密码）…"
  mkdir -p "$INSTALL_DIR/runtime"
  rm -rf "$INSTALL_DIR/runtime/python"
  if tar -xzf "$BUNDLED" -C "$INSTALL_DIR/runtime"; then
    PY="$INSTALL_DIR/runtime/python/bin/python3"
  else
    warn "内置运行时解压失败（压缩包可能损坏），改用系统 Python。"
  fi
fi

find_python() {
  local c
  for c in /opt/homebrew/bin/python3.11 /usr/local/bin/python3.11 \
           "$(command -v python3.11 2>/dev/null)" \
           /opt/homebrew/bin/python3.10 /usr/local/bin/python3.10 \
           "$(command -v python3.10 2>/dev/null)" \
           /opt/homebrew/bin/python3 /usr/local/bin/python3 \
           /usr/bin/python3 "$(command -v python3 2>/dev/null)"; do
    [ -n "$c" ] && [ -x "$c" ] || continue
    if "$c" -c 'import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,11) else 1)' >/dev/null 2>&1; then
      echo "$c"; return 0
    fi
  done
  return 1
}

if [ ! -x "$PY" ]; then
  PY="$(find_python || true)"
fi
if [ -z "$PY" ] || [ ! -x "$PY" ]; then
  warn "既没有内置运行时，系统里也没有 Python 3.10 / 3.11（3.12 及以上不支持）。"
  if command -v brew >/dev/null 2>&1; then
    say "检测到 Homebrew，正在安装 Python 3.11，过程中可能要求输入开机密码。"
    brew install python@3.11 || die "Homebrew 安装 Python 失败，请手动安装后重跑本程序。"
    PY="$(brew --prefix)/bin/python3.11"
  else
    err "请先安装 Python 3.11，两种方式任选："
    echo "  A（推荐，图形向导）：浏览器打开 https://www.python.org/downloads/ 下载 macOS universal2 的 3.11 安装包，双击装完再重跑本程序"
    echo "  B（命令行）：先装 Homebrew（https://brew.sh ），再执行  brew install python@3.11"
    echo
    read -r -p "按回车键关闭窗口…" _
    exit 1
  fi
fi
ok "使用 Python：$PY（$("$PY" -V 2>&1)）"

# ---------- 3. ffmpeg（可选，用于部分音频格式与预训练组件） ----------
if ! command -v ffmpeg >/dev/null 2>&1; then
  warn "未检测到 ffmpeg（可选组件）。有 Homebrew 会自动装，没有则跳过。"
  if command -v brew >/dev/null 2>&1; then brew install ffmpeg || warn "ffmpeg 安装失败，主功能通常仍可用。"; fi
else
  ok "ffmpeg 已就绪：$(command -v ffmpeg)"
fi

# ---------- 4. 复制程序文件 ----------
say "复制程序文件…"
rm -rf "$INSTALL_DIR/app"
mkdir -p "$INSTALL_DIR/app"
cp -R "$PKG_DIR/app/." "$INSTALL_DIR/app/" || die "复制失败（检查磁盘空间）"
mkdir -p "$INSTALL_DIR/app/outputs" "$INSTALL_DIR/app/checkpoints_2"

# ---------- 5. 虚拟环境 ----------
if [ ! -x "$INSTALL_DIR/.venv/bin/python" ]; then
  say "创建独立运行环境…"
  "$PY" -m venv "$INSTALL_DIR/.venv" || die "创建虚拟环境失败"
fi
VPY="$INSTALL_DIR/.venv/bin/python"
say "更新 pip…"
"$VPY" -m pip install --upgrade pip setuptools wheel >/dev/null || die "pip 升级失败，请检查网络后重试"

# ---------- 6. 安装依赖 ----------
if [ "$ARCH" = "x86_64" ]; then
  warn "检测到 Intel Mac：PyTorch 官方从 2.3 起不再提供 Intel Mac 版本，最高只能装到 2.2.2。"
  warn "IndexTTS2 依赖较新的 torch 行为，Intel Mac 上没有 Metal 加速、也很可能跑不通。"
  read -r -p "仍要继续安装吗？输入 yes 继续，其它任意键退出：" _go
  [ "${_go:-}" = "yes" ] || die "已取消。建议换一台 Apple Silicon（M 系列）的 Mac。"
  TORCH_PIN="torch==2.2.2 torchaudio==2.2.2"
else
  TORCH_PIN="torch==2.8.0 torchaudio==2.8.0"
fi
say "安装 PyTorch（$TORCH_PIN，下载约 200~600MB，几分钟）…"
# shellcheck disable=SC2086
if ! "$VPY" -m pip install --no-cache-dir $TORCH_PIN; then
  warn "指定版本没装上，改用最新版重试…"
  "$VPY" -m pip install --no-cache-dir torch torchaudio || die "PyTorch 安装失败，请检查网络（公司网络可能需要代理）后重试"
fi

say "安装其余依赖（下载约 1~2GB，时间较长，请勿关闭窗口）…"
if ! "$VPY" -m pip install --no-cache-dir -r "$PKG_DIR/requirements-mac.txt"; then
  warn "严格版本安装失败，改用宽松版本再试一次（个别库版本有差异，通常不影响使用）…"
  LOOSE=$(grep -v '^[[:space:]]*#' "$PKG_DIR/requirements-mac.txt" | sed 's/==[^ ;]*//' | grep -v '^[[:space:]]*$' | tr '\n' ' ')
  # shellcheck disable=SC2086
  "$VPY" -m pip install --no-cache-dir $LOOSE || warn "仍有依赖安装失败。可以先把程序跑起来，出错时把报错发给我再补装。"
fi

# ---------- 6.5 让 python 能找到源码（等价于 Windows 版的 editable 安装） ----------
SITE=$("$VPY" -c 'import site; print(site.getsitepackages()[0])' 2>/dev/null)
if [ -n "${SITE:-}" ] && [ -d "$SITE" ]; then
  printf '%s\n' "$INSTALL_DIR/app" > "$SITE/indextts_local.pth"
  ok "已注册源码路径：$SITE/indextts_local.pth"
fi

# ---------- 6.6 安装自检 ----------
say "自检：导入核心模块（不加载模型，约 10~40 秒）…"
if "$VPY" -c "import sys; sys.path.insert(0,'$INSTALL_DIR/app'); import torch, transformers, gradio; from indextts.infer_v2 import IndexTTS2; print('torch', torch.__version__, '| mps available:', torch.backends.mps.is_available())"; then
  ok "自检通过：核心模块可正常导入"
else
  warn "自检未通过（依赖装了但导入报错）。把上面的红色报错发我，我按具体库给替代版本。"
fi
# ---------- 7. 启动器 + 桌面快捷方式 ----------
cp "$PKG_DIR/启动 IndexTTS2.command" "$INSTALL_DIR/启动 IndexTTS2.command" || die "写入启动器失败"
chmod +x "$INSTALL_DIR/启动 IndexTTS2.command"
cp "$PKG_DIR/使用说明（Mac版）.txt" "$INSTALL_DIR/使用说明（Mac版）.txt" 2>/dev/null

ALIAS=""
if [ -d "$HOME/Desktop" ]; then
  _alias="$HOME/Desktop/IndexTTS2 声音克隆.command"
  rm -f "$_alias"
  if ln -s "$INSTALL_DIR/启动 IndexTTS2.command" "$_alias" 2>/dev/null; then
    ALIAS="$_alias"
    ok "已在桌面创建快捷方式：$ALIAS"
  elif printf '#!/bin/bash\nexec "%s"\n' "$INSTALL_DIR/启动 IndexTTS2.command" > "$_alias" 2>/dev/null; then
    chmod +x "$_alias"
    ALIAS="$_alias"
    ok "已在桌面创建启动器：$ALIAS"
  else
    warn "桌面快捷方式创建失败（不影响使用），请直接运行：$INSTALL_DIR/启动 IndexTTS2.command"
  fi
fi

say "安装完成 ✅"
cat <<EOF

安装位置      : $INSTALL_DIR
桌面快捷方式  : ${ALIAS:-（未创建，请直接用安装目录里的「启动 IndexTTS2.command」）}
访问地址      : http://127.0.0.1:$PORT

注意：第一次启动会自动下载模型（约 8.3GB，存到
      $INSTALL_DIR/app/checkpoints_2 ），下载完成前没有网页界面，
      窗口里会一直滚动下载日志。之后每次启动约 1~3 分钟。

EOF
read -r -p "现在启动吗？直接回车＝启动，输入 n ＝稍后自己启动：" ans
case "$ans" in
  n|N) echo "好的，之后双击桌面的「IndexTTS2 声音克隆」即可。";;
  *)   open "$INSTALL_DIR/启动 IndexTTS2.command" 2>/dev/null || "$INSTALL_DIR/启动 IndexTTS2.command";;
esac
echo
read -r -p "按回车键关闭本窗口…" _
exit 0
