"""应用装配：命令行参数、托盘菜单、主循环。"""
from __future__ import annotations

import argparse
import math
import sys

from .config import Config
from .overlay import Overlay
from .qtcompat import (Qt, QApplication, QPainter, QColor, QPen, QPixmap,
                       QIcon, QPointF, QMenu, QSystemTrayIcon)
from .qtcompat import E


def build_icon(mode: str, size: int = 64) -> QIcon:
    pm = QPixmap(size, size)
    pm.fill(E(Qt, "transparent"))
    painter = QPainter(pm)
    painter.setRenderHint(E(QPainter, "Antialiasing"), True)

    if mode == "snow":
        pen = QPen(QColor("#8ad4ff"))
        pen.setWidthF(size * 0.06)
        pen.setCapStyle(E(Qt, "RoundCap"))
        painter.setPen(pen)
        cx = cy = size / 2.0
        radius = size * 0.36
        for i in range(3):
            ang = math.pi / 3 * i
            dx, dy = math.cos(ang) * radius, math.sin(ang) * radius
            painter.drawLine(QPointF(cx - dx, cy - dy), QPointF(cx + dx, cy + dy))
    else:
        pen = QPen(QColor("#7fbfff"))
        pen.setWidthF(size * 0.07)
        pen.setCapStyle(E(Qt, "RoundCap"))
        painter.setPen(pen)
        for x in (0.32, 0.5, 0.68):
            painter.drawLine(QPointF(size * x, size * 0.18),
                             QPointF(size * (x - 0.08), size * 0.82))
    painter.end()
    return QIcon(pm)


def parse_args(argv):
    ap = argparse.ArgumentParser(
        prog="desktop-weather",
        description="桌面雨雪特效：透明置顶、鼠标穿透，不影响正常操作。")
    ap.add_argument("--mode", choices=("snow", "rain"))
    ap.add_argument("--density", type=int)
    ap.add_argument("--speed", type=float)
    ap.add_argument("--wind", type=float, help="-1.0 ~ 1.0，正数向右飘")
    ap.add_argument("--fps", type=int)
    ap.add_argument("--color", help="例如 #FFFFFF")
    ap.add_argument("--opacity", type=float, help="0.0 ~ 1.0")
    ap.add_argument("--scale", type=float)
    ap.add_argument("--no-tray", action="store_true")
    ap.add_argument("--no-antialias", action="store_true")
    ap.add_argument("--config", help="配置文件路径")
    ap.add_argument("--save-config", action="store_true", help="保存当前参数到配置文件")
    return ap.parse_args(argv)


def main(argv=None):
    args = parse_args(argv)

    cfg = Config.load(args.config)
    for key in ("mode", "density", "speed", "wind", "fps", "color", "opacity", "scale"):
        value = getattr(args, key)
        if value is not None:
            setattr(cfg, key, value)
    if args.no_tray:
        cfg.tray = False
    if args.no_antialias:
        cfg.antialias = False

    try:
        cfg.wind = max(-1.0, min(1.0, float(cfg.wind)))
        cfg.opacity = max(0.0, min(1.0, float(cfg.opacity)))
        cfg.fps = max(10, min(120, int(cfg.fps)))
    except (TypeError, ValueError):
        pass

    if args.save_config:
        print(f"[weatherfx] 配置已保存到 {cfg.save(args.config)}")

    for attr in ("AA_EnableHighDpiScaling", "AA_UseHighDpiPixmaps"):
        try:
            QApplication.setAttribute(E(Qt, attr), True)
        except AttributeError:
            pass

    app = QApplication(sys.argv[:1])
    app.setApplicationName("Desktop Weather FX")
    app.setQuitOnLastWindowClosed(False)

    overlay = Overlay(cfg)
    overlay.show()

    tray = None
    if cfg.tray and QSystemTrayIcon.isSystemTrayAvailable():
        tray = QSystemTrayIcon(build_icon(cfg.mode), app)
        tray.setToolTip("桌面雨雪特效")

        menu = QMenu()
        act_snow = menu.addAction("下雪")
        act_rain = menu.addAction("下雨")
        menu.addSeparator()
        act_pause = menu.addAction("暂停")
        menu.addSeparator()
        act_quit = menu.addAction("退出")

        state = {"paused": False}

        def switch(mode: str):
            overlay.set_mode(mode)
            overlay.cfg.mode = mode
            tray.setIcon(build_icon(mode))

        def toggle_pause():
            state["paused"] = not state["paused"]
            overlay.set_paused(state["paused"])
            act_pause.setText("继续" if state["paused"] else "暂停")

        act_snow.triggered.connect(lambda: switch("snow"))
        act_rain.triggered.connect(lambda: switch("rain"))
        act_pause.triggered.connect(toggle_pause)
        act_quit.triggered.connect(app.quit)

        tray.setContextMenu(menu)
        tray.show()

    return app.exec() if hasattr(app, "exec") else app.exec_()