#!/usr/bin/env bash
set -euo pipefail

PREFIX="${HOME}/.local"
APP_DIR="${PREFIX}/share/desktop-weather"
BIN_LINK="${PREFIX}/bin/desktop-weather"
DESKTOP_DIR="${PREFIX}/share/applications"
DESKTOP_FILE="${DESKTOP_DIR}/desktop-weather.desktop"
AUTOSTART_DIR="${HOME}/.config/autostart"
AUTOSTART_FILE="${AUTOSTART_DIR}/desktop-weather.desktop"
NO_AUTOSTART=0
DRY=0

for arg in "$@"; do
  case "$arg" in
    --no-autostart) NO_AUTOSTART=1 ;;
    --dry-run) DRY=1 ;;
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
    *)
      echo "未知参数: $arg"
      echo "用法: bash scripts/install.sh [--prefix=路径] [--no-autostart] [--dry-run]"
      exit 1
      ;;
  esac
done

APP_DIR="${PREFIX}/share/desktop-weather"
BIN_LINK="${PREFIX}/bin/desktop-weather"
DESKTOP_DIR="${PREFIX}/share/applications"
DESKTOP_FILE="${DESKTOP_DIR}/desktop-weather.desktop"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

run() {
  if [ "$DRY" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    eval "$@"
  fi
}

if ! command -v python3 >/dev/null 2>&1; then
  echo "未找到 python3，请先安装 Python 3.8+"
  exit 1
fi

echo "==> 安装到 ${APP_DIR}"
run "mkdir -p '${APP_DIR}' '${PREFIX}/bin' '${DESKTOP_DIR}'"
run "cp '${SRC_DIR}/run.py' '${APP_DIR}/run.py'"
run "rm -rf '${APP_DIR}/weatherfx'"
run "cp -R '${SRC_DIR}/weatherfx' '${APP_DIR}/weatherfx'"
run "cp '${SRC_DIR}/requirements.txt' '${APP_DIR}/requirements.txt'"

echo "==> 检查 Qt 绑定"
HAVE_QT=0
if python3 -c "import PySide6" >/dev/null 2>&1; then
  echo "使用系统 PySide6"
  HAVE_QT=1
elif python3 -c "import PyQt6" >/dev/null 2>&1; then
  echo "使用系统 PyQt6"
  HAVE_QT=1
elif python3 -c "import PyQt5" >/dev/null 2>&1; then
  echo "使用系统 PyQt5"
  HAVE_QT=1
fi

if [ "$HAVE_QT" -eq 0 ]; then
  echo "系统未安装 Qt 绑定，尝试创建 venv 并安装 PySide6..."
  if [ "$DRY" -eq 1 ]; then
    echo "[dry-run] python3 -m venv '${APP_DIR}/.venv'"
    echo "[dry-run] '${APP_DIR}/.venv/bin/pip' install PySide6"
  else
    python3 -m venv "${APP_DIR}/.venv"
    "${APP_DIR}/.venv/bin/pip" install --upgrade pip
    if ! "${APP_DIR}/.venv/bin/pip" install PySide6; then
      echo "pip 安装 PySide6 失败。Debian 系可尝试："
      echo "  sudo apt install -y python3-pyqt5"
      exit 1
    fi
  fi
fi

echo "==> 创建启动器 ${BIN_LINK}"
if [ -x "${APP_DIR}/.venv/bin/python" ]; then
  PY_CMD="${APP_DIR}/.venv/bin/python"
else
  PY_CMD="python3"
fi

if [ "$DRY" -eq 1 ]; then
  echo "[dry-run] 写入 ${BIN_LINK}"
else
  cat > "${BIN_LINK}" <<EOF
#!/usr/bin/env bash
exec "${PY_CMD}" "${APP_DIR}/run.py" "\$@"
EOF
  chmod +x "${BIN_LINK}"
fi

echo "==> 安装桌面菜单项"
if [ "$DRY" -eq 1 ]; then
  echo "[dry-run] cp '${SCRIPT_DIR}/desktop-weather.desktop' '${DESKTOP_FILE}'"
else
  sed "s|Exec=.*|Exec=${BIN_LINK} --mode snow|" \
    "${SCRIPT_DIR}/desktop-weather.desktop" > "${DESKTOP_FILE}"
fi

if [ "$NO_AUTOSTART" -eq 0 ]; then
  echo "==> 安装开机自启项"
  run "mkdir -p '${AUTOSTART_DIR}'"
  run "cp '${DESKTOP_FILE}' '${AUTOSTART_FILE}'"
fi

echo
echo "安装完成。"
echo "启动：${BIN_LINK} --mode snow"
echo "或从应用菜单打开：桌面雨雪特效"
echo "卸载：bash scripts/uninstall.sh --dry-run  然后  bash scripts/uninstall.sh"