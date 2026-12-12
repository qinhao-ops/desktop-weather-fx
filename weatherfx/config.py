"""配置：默认值 + JSON 读写。"""
from __future__ import annotations

import json
import os
from dataclasses import dataclass, asdict, fields

CONFIG_DIR = os.path.join(os.path.expanduser("~"), ".config", "desktop-weather")
DEFAULT_PATH = os.path.join(CONFIG_DIR, "config.json")


@dataclass
class Config:
    mode: str = "snow"
    density: int = 260
    speed: float = 1.0
    wind: float = 0.25
    fps: int = 45
    color: str = "#FFFFFF"
    opacity: float = 0.85
    scale: float = 1.0
    antialias: bool = True
    tray: bool = True

    @classmethod
    def load(cls, path: str | None = None) -> "Config":
        path = path or DEFAULT_PATH
        cfg = cls()
        if os.path.isfile(path):
            try:
                with open(path, "r", encoding="utf-8") as f:
                    data = json.load(f)
                valid = {f.name for f in fields(cls)}
                for k, v in data.items():
                    if k in valid:
                        setattr(cfg, k, v)
            except Exception as exc:
                print(f"[weatherfx] 配置文件读取失败，改用默认值: {exc}")
        return cfg

    def save(self, path: str | None = None) -> str:
        path = path or DEFAULT_PATH
        folder = os.path.dirname(os.path.abspath(path))
        os.makedirs(folder, exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            json.dump(asdict(self), f, ensure_ascii=False, indent=2)
        return path