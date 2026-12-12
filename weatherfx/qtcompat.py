"""Qt 绑定兼容层：PySide6 / PyQt6 / PyQt5 均可运行。"""

QT_BINDING = None

try:
    from PySide6.QtCore import Qt, QTimer, QPointF, QLineF, QElapsedTimer
    from PySide6.QtGui import QPainter, QColor, QPen, QPixmap, QIcon, QAction
    from PySide6.QtWidgets import QApplication, QWidget, QSystemTrayIcon, QMenu
    QT_BINDING = "PySide6"
except ImportError:
    try:
        from PyQt6.QtCore import Qt, QTimer, QPointF, QLineF, QElapsedTimer
        from PyQt6.QtGui import QPainter, QColor, QPen, QPixmap, QIcon, QAction
        from PyQt6.QtWidgets import QApplication, QWidget, QSystemTrayIcon, QMenu
        QT_BINDING = "PyQt6"
    except ImportError:
        from PyQt5.QtCore import Qt, QTimer, QPointF, QLineF, QElapsedTimer
        from PyQt5.QtGui import QPainter, QColor, QPen, QPixmap, QIcon
        from PyQt5.QtWidgets import (QApplication, QWidget, QSystemTrayIcon,
                                     QMenu, QAction)
        QT_BINDING = "PyQt5"


def E(container, name):
    """跨绑定获取枚举值。"""
    if hasattr(container, name):
        return getattr(container, name)
    for attr in dir(container):
        sub = getattr(container, attr)
        if isinstance(sub, type) and hasattr(sub, name):
            return getattr(sub, name)
    raise AttributeError(f"{container!r} 中不存在枚举 {name}")