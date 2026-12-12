#!/usr/bin/env bash
set -euo pipefail

PREFIX="${HOME}/.local"
APP_DIR="${PREFIX}/share/desktop-weather"
BIN_LINK="${PREFIX}/bin/desktop-weather"
DESKTOP_FILE="${PREFIX}/share/applications/desktop-weather.desktop"
AUTOSTART_FILE="${HOME}/.config/autostart/desktop-weather.desktop"
CONFIG_DIR="${HOME}/.config/desktop-weather"
PURGE=0
DRY=0

for arg in "$@"; do
  case "$arg" in
    --purge) PURGE=1 ;;
    --dry-run) DRY=1 ;;
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
    *)
      echo "未知参数: $arg"
      echo "用法: bash scripts/uninstall.sh [--prefix=路径] [--purge] [--dry-run]"
      exit 1
      ;;
  esac
done

APP_DIR="${PREFIX}/share/desktop-weather"
BIN_LINK="${PREFIX}/bin/desktop-weather"
DESKTOP_FILE="${PREFIX}/share/applications/desktop-weather.desktop"

remove() {
  local target="$1"
  [ -e "$target" ] || [ -L "$target" ] || return 0
  if [ "$DRY" -eq 1 ]; then
    echo "[dry-run] rm -rf '$target'"
  else
    rm -rf -- "$target"
  fi
}

if [ -z "$APP_DIR" ] || [ "$APP_DIR" = "/" ]; then
  echo "拒绝删除：安装路径异常"
  exit 1
fi
case "$APP_DIR" in
  *desktop-weather*) ;;
  *)
    echo "拒绝删除：路径不包含 desktop-weather，可能是 --prefix 写错了"
    exit 1
    ;;
esac

remove "$BIN_LINK"
remove "$DESKTOP_FILE"
remove "$AUTOSTART_FILE"
remove "$APP_DIR"

if [ "$PURGE" -eq 1 ]; then
  remove "$CONFIG_DIR"
  echo "已删除配置目录：$CONFIG_DIR"
else
  echo "已保留配置目录：$CONFIG_DIR（如需删除请加 --purge）"
fi

echo "卸载完成。"