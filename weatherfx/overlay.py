"""透明、置顶、点击穿透的全屏特效窗口。"""
from __future__ import annotations

import math
import random

from .qtcompat import (Qt, QTimer, QPointF, QLineF, QElapsedTimer,
                       QPainter, QColor, QPen, QWidget, QApplication)
from .qtcompat import E

SNOW_SIZE_STEPS = (1.4, 2.4, 3.4, 4.4)


class Particle:
    __slots__ = ("x", "y", "vy", "size", "alpha", "phase", "sway", "amp")

    def __init__(self):
        self.x = 0.0
        self.y = 0.0
        self.vy = 0.0
        self.size = 1.0
        self.alpha = 1.0
        self.phase = 0.0
        self.sway = 0.0
        self.amp = 0.0


class Overlay(QWidget):
    def __init__(self, cfg):
        super().__init__(None)
        self.cfg = cfg
        self._parts: list[Particle] = []
        self._w = 0
        self._h = 0

        self._setup_window()
        self._bind_screen()
        self._build_particles()

        self._elapsed = QElapsedTimer()
        self._elapsed.start()
        self._last = 0.0

        self._timer = QTimer(self)
        self._timer.timeout.connect(self._tick)
        self._apply_fps()

    def _setup_window(self):
        flags = E(Qt, "FramelessWindowHint")
        for name in ("WindowStaysOnTopHint", "Tool",
                     "WindowDoesNotAcceptFocus", "WindowTransparentForInput"):
            try:
                flags = flags | E(Qt, name)
            except AttributeError:
                pass
        self.setWindowFlags(flags)

        for attr in ("WA_TranslucentBackground", "WA_TransparentForMouseEvents",
                     "WA_ShowWithoutActivating", "WA_NoSystemBackground"):
            try:
                self.setAttribute(E(Qt, attr), True)
            except AttributeError:
                pass
        self.setFocusPolicy(E(Qt, "NoFocus"))
        self.setWindowTitle("Desktop Weather FX")

    def _bind_screen(self):
        screen = QApplication.primaryScreen()
        geo = screen.virtualGeometry()
        self.setGeometry(geo)
        self._w, self._h = geo.width(), geo.height()
        try:
            screen.geometryChanged.connect(self._on_screen_changed)
        except Exception:
            pass

    def _on_screen_changed(self, *args):
        geo = QApplication.primaryScreen().virtualGeometry()
        self.setGeometry(geo)
        self._w, self._h = geo.width(), geo.height()
        self._build_particles()

    def _build_particles(self):
        cfg = self.cfg
        area = max(1, self._w * self._h)
        count = int(cfg.density * area / (1920 * 1080))
        count = max(30, min(count, 4000))
        self._parts = [self._new_particle(spread=True) for _ in range(count)]

    def _new_particle(self, spread: bool = False) -> Particle:
        cfg = self.cfg
        w, h = self._w, self._h
        p = Particle()
        p.x = random.uniform(-20, w + 20)
        p.y = random.uniform(-20, h) if spread else random.uniform(-h * 0.3, -10)

        if cfg.mode == "snow":
            p.size = random.uniform(1.2, 3.6) * cfg.scale
            p.vy = random.uniform(28, 85) * (p.size / 2.4)
            p.phase = random.uniform(0, math.tau)
            p.sway = random.uniform(0.8, 2.2)
            p.amp = random.uniform(12, 45)
            p.alpha = random.uniform(0.45, 1.0)
        else:
            p.size = random.uniform(10, 28) * cfg.scale
            p.vy = random.uniform(750, 1500) * cfg.scale
            p.alpha = random.uniform(0.25, 0.75)
        return p

    def _respawn(self, p: Particle):
        w, h = self._w, self._h
        p.y = -random.uniform(10, max(20, h * 0.3)) - p.size
        p.x = random.uniform(-20, w + 20)
        if self.cfg.mode == "snow":
            p.phase = random.uniform(0, math.tau)

    def _apply_fps(self):
        interval = max(1, int(1000 / max(1, self.cfg.fps)))
        self._timer.start(interval)

    def set_paused(self, paused: bool):
        if paused:
            self._timer.stop()
        else:
            self._last = self._elapsed.elapsed() / 1000.0
            self._apply_fps()

    def set_mode(self, mode: str):
        if mode == self.cfg.mode:
            return
        self.cfg.mode = mode
        self._build_particles()
        self.update()

    def _tick(self):
        now = self._elapsed.elapsed() / 1000.0
        dt = now - self._last
        self._last = now
        if dt <= 0 or dt > 0.25:
            dt = 1.0 / max(1, self.cfg.fps)
        self._update(dt)
        self.update()

    def _update(self, dt: float):
        cfg = self.cfg
        w, h = self._w, self._h
        speed, wind = cfg.speed, cfg.wind

        if cfg.mode == "snow":
            for p in self._parts:
                p.y += p.vy * speed * dt
                p.phase += p.sway * dt
                p.x += (wind * 95.0 + math.sin(p.phase) * p.amp) * dt
                if p.y > h + 10 or p.x < -60 or p.x > w + 60:
                    self._respawn(p)
        else:
            for p in self._parts:
                p.y += p.vy * speed * dt
                p.x += wind * p.vy * 0.45 * dt
                if p.y > h + p.size or p.x < -80 or p.x > w + 80:
                    self._respawn(p)

    def paintEvent(self, event):
        if not self._parts:
            return
        cfg = self.cfg
        painter = QPainter(self)
        if cfg.antialias:
            painter.setRenderHint(E(QPainter, "Antialiasing"), True)

        base = QColor(cfg.color)
        opacity = max(0.0, min(1.0, cfg.opacity))

        if cfg.mode == "snow":
            self._paint_snow(painter, base, opacity)
        else:
            self._paint_rain(painter, base, opacity)

    def _paint_snow(self, painter: QPainter, base: QColor, opacity: float):
        buckets: dict[tuple[int, int], list[QPointF]] = {}
        for p in self._parts:
            size_idx = min(3, max(0, int(p.size / 1.4)))
            alpha_idx = min(3, int(p.alpha * 4))
            key = (size_idx, alpha_idx)
            buckets.setdefault(key, []).append(QPointF(p.x, p.y))

        for (size_idx, alpha_idx), points in buckets.items():
            color = QColor(base)
            color.setAlphaF(min(1.0, (alpha_idx + 1) / 4.0 * opacity))
            pen = QPen(color)
            pen.setWidthF(SNOW_SIZE_STEPS[size_idx] * self.cfg.scale)
            pen.setCapStyle(E(Qt, "RoundCap"))
            painter.setPen(pen)
            painter.drawPoints(points)

    def _paint_rain(self, painter: QPainter, base: QColor, opacity: float):
        wind = self.cfg.wind
        buckets: dict[int, list[QLineF]] = {}
        for p in self._parts:
            alpha_idx = min(5, int(p.alpha * 6))
            tail_x = p.x - wind * p.size * 0.5
            tail_y = p.y - p.size
            buckets.setdefault(alpha_idx, []).append(
                QLineF(p.x, p.y, tail_x, tail_y))

        width = max(0.8, 1.1 * self.cfg.scale)
        for alpha_idx, lines in buckets.items():
            color = QColor(base)
            color.setAlphaF(min(1.0, (alpha_idx + 1) / 6.0 * opacity))
            pen = QPen(color)
            pen.setWidthF(width)
            pen.setCapStyle(E(Qt, "RoundCap"))
            painter.setPen(pen)
            painter.drawLines(lines)