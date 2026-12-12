#!/usr/bin/env python3
"""桌面雨雪特效 - 入口脚本"""
import sys
from weatherfx.app import main

if __name__ == "__main__":
    sys.exit(main() or 0)