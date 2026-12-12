#!/usr/bin/env bash
# 远程一键安装入口：curl -fsSL <URL> | bash
# 作用：下载仓库压缩包 → 解压到临时目录 → 调用仓库内的 scripts/install.sh
set -euo pipefail

REPO="${WEATHERFX_REPO:-<你的用户名>/desktop-weather-fx}"
REF="${WEATHERFX_REF:-main}"
TARBALL="https://github.com/${REPO}/archive/refs/heads/${REF}.tar.gz"

# tag 形式：WEATHERFX_REF=v0.1.0 时换成 tags 路径
case "$REF" in
  v*) TARBALL="https://github.com/${REPO}/archive/refs/tags/${REF}.tar.gz" ;;
esac

if ! command -v curl >/dev/null 2>&1; then
  echo "需要 curl，请先安装：sudo apt install -y curl"
  exit 1
fi
if ! command -v tar >/dev/null 2>&1; then
  echo "需要 tar，请先安装：sudo apt install -y tar"
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "==> 下载 ${REPO}@${REF}"
if ! curl -fsSL "${TARBALL}" -o "${TMP_DIR}/src.tar.gz"; then
  echo "下载失败：${TARBALL}"
  echo "请检查仓库名、分支名，或网络是否能访问 GitHub。"
  exit 1
fi

echo "==> 解压"
tar -xzf "${TMP_DIR}/src.tar.gz" -C "${TMP_DIR}"

SRC_DIR="$(find "${TMP_DIR}" -maxdepth 1 -mindepth 1 -type d | head -n 1)"
if [ ! -f "${SRC_DIR}/run.py" ] || [ ! -f "${SRC_DIR}/scripts/install.sh" ]; then
  echo "解压后的目录结构不对，缺少 run.py 或 scripts/install.sh"
  exit 1
fi

echo "==> 调用仓库内安装脚本"
cd "${SRC_DIR}"
bash scripts/install.sh "$@"