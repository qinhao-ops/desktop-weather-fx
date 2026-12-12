# desktop-weather-fx

桌面雨雪特效：透明置顶、鼠标穿透，不影响正常操作。
基于 Python + Qt，支持 Windows 与银河麒麟/统信 UOS 等 Linux 桌面。

## 特性

- **透明全屏叠加层**：覆盖整个桌面，不遮挡、不抢焦点
- **鼠标点击穿透**：可以直接点击桌面图标和其他窗口
- **雨 / 雪两种模式**：托盘菜单一键切换
- **参数可调**：粒子数量、速度、风向、透明度、帧率、颜色、尺寸
- **自动适配**：高 DPI、多显示器
- **配置持久化**：命令行参数可保存到配置文件
- **用户级安装**：安装 / 卸载脚本不污染系统，默认保留用户配置
- **跨平台**：Windows 10/11、银河麒麟、统信 UOS 等 Debian 系 Linux

## 截图

> 建议放一张 GIF：桌面下雨 + 下雪切换，鼠标正常点击图标。
>
> `docs/preview.gif`

## 支持矩阵

| 系统 / 环境 | 状态 | 说明 |
|---|---|---|
| Windows 10 / 11 x64 | ✅ 推荐 | 使用 PySide6，透明、穿透、托盘最稳 |
| Windows 7 / 8.1 x64 | ⚠️ 可用 | 建议 PyQt5，新版 PySide6 不一定支持 |
| Windows ARM64 | ⚠️ 待验证 | 取决于是否有对应 Qt 绑定轮子 |
| 银河麒麟 / 统信 UOS x86_64 | ✅ 推荐 | 优先系统 `python3-pyqt5`，X11 下效果最好 |
| 银河麒麟 ARM64（飞腾 / 鲲鹏） | ✅ 较推荐 | 系统源里的 `python3-pyqt5` 最稳 |
| 银河麒麟 LoongArch（龙芯） | ⚠️ 待验证 | 取决于系统源是否提供 Qt 绑定 |
| Ubuntu / Debian / Fedora 等 Linux | ✅ 可用 | X11 下正常，Wayland 有限制 |
| Linux Wayland | ⚠️ 有限制 | 点击穿透 / 置顶可能被合成器限制，建议 X11 |
| macOS | ❌ 未验证 | 点击穿透需要额外适配，不承诺支持 |

## 环境要求

- Python 3.8+
- Qt 绑定三选一，程序会自动检测：
  - `PySide6`（Windows 推荐）
  - `PyQt6`
  - `PyQt5`（银河麒麟 / UOS 系统源常见）
- Linux 需要桌面合成器开启，否则透明背景可能变黑
- 系统托盘可选：GNOME 默认可能不显示，需要 AppIndicator 扩展，也可用 `--no-tray` 关闭

## 安装

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1
```

手动安装：

```powershell
python -m venv .venv
.venv\Scripts\activate
pip install PySide6
python run.py --mode snow
```

### Linux / 银河麒麟 / 统信 UOS

```bash
bash scripts/install.sh
```

手动安装：

```bash
# Debian 系优先使用系统包
sudo apt install -y python3-pyqt5
python3 run.py --mode snow
```

如果系统源没有 Qt 绑定，安装脚本会回退到虚拟环境 + pip 安装。

## 运行

```bash
# 默认下雪
python run.py

# 下雨
python run.py --mode rain

# 调大密度、加一点风
python run.py --mode snow --density 400 --wind 0.4
```

启动后右下角会出现托盘图标，右键菜单支持：

- 下雪
- 下雨
- 暂停 / 继续
- 退出

## 命令行参数

| 参数 | 说明 | 默认值 |
|---|---|---|
| `--mode {snow,rain}` | 雨雪模式 | `snow` |
| `--density N` | 1080p 基准下的粒子数，按屏幕面积缩放 | `260` |
| `--speed F` | 全局速度倍率 | `1.0` |
| `--wind F` | 风向，`-1.0` ~ `1.0`，正数向右 | `0.25` |
| `--fps N` | 刷新率 | `45` |
| `--color HEX` | 粒子颜色 | `#FFFFFF` |
| `--opacity F` | 全局不透明度，`0.0` ~ `1.0` | `0.85` |
| `--scale F` | 粒子尺寸倍率 | `1.0` |
| `--no-tray` | 不显示托盘图标 | 关闭 |
| `--no-antialias` | 关闭抗锯齿（省 CPU） | 关闭 |
| `--config PATH` | 指定配置文件路径 | 默认路径 |
| `--save-config` | 保存当前参数到配置文件 | 关闭 |

## 配置文件

默认路径：

```text
~/.config/desktop-weather/config.json
```

Windows 下同样是用户主目录下的 `.config/desktop-weather/config.json`。
可以通过 `--config` 指定其他路径。

示例：

```json
{
  "mode": "snow",
  "density": 260,
  "speed": 1.0,
  "wind": 0.25,
  "fps": 45,
  "color": "#FFFFFF",
  "opacity": 0.85,
  "scale": 1.0,
  "antialias": true,
  "tray": true
}
```

把当前命令行参数写入配置：

```bash
python run.py --mode rain --density 350 --save-config
```

## 卸载

### Linux / 银河麒麟 / 统信 UOS

```bash
# 先预览将要删除的内容
bash scripts/uninstall.sh --dry-run

# 正式卸载，默认保留配置
bash scripts/uninstall.sh

# 连配置一起删除
bash scripts/uninstall.sh --purge
```

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts/uninstall.ps1 -DryRun
powershell -ExecutionPolicy Bypass -File scripts/uninstall.ps1
powershell -ExecutionPolicy Bypass -File scripts/uninstall.ps1 -Purge
```

卸载脚本只删除自己创建的启动器、快捷方式、安装目录和开机自启项；
**默认保留** `~/.config/desktop-weather/config.json`，只有 `--purge` / `-Purge` 才会删除。

## 已知限制

- **Wayland**：点击穿透和全局置顶可能被合成器限制，建议使用 X11 会话
- **GNOME 托盘**：默认不显示托盘图标，需要 AppIndicator 扩展，或使用 `--no-tray`
- **Windows ARM64、龙芯 LoongArch、macOS**：未验证，取决于 Qt 绑定是否可用
- **独占全屏游戏 / 部分远程桌面会话**：叠加层可能不显示
- **无合成器的极简 Linux 环境**：透明背景可能变黑
- **性能**：粒子数过高或帧率过高会增加 CPU / GPU 占用，可用 `--density`、`--fps` 调低

## 项目结构

```text
desktop-weather-fx/
├── run.py                  # 入口
├── weatherfx/
│   ├── __init__.py
│   ├── qtcompat.py         # PySide6 / PyQt6 / PyQt5 兼容层
│   ├── config.py           # 配置读写
│   ├── overlay.py          # 透明叠加窗口与粒子
│   └── app.py              # 应用装配、托盘、命令行
├── scripts/
│   ├── install.sh          # Linux / 麒麟安装
│   ├── uninstall.sh        # Linux / 麒麟卸载
│   ├── install.ps1         # Windows 安装
│   ├── uninstall.ps1       # Windows 卸载
│   └── desktop-weather.desktop
├── requirements.txt
├── LICENSE
└── README.md
```

## 开发

```bash
git clone https://github.com/<yourname>/desktop-weather-fx.git
cd desktop-weather-fx
python3 -m venv .venv
. .venv/bin/activate
pip install PySide6
python run.py --mode snow
```

程序启动时会自动检测可用的 Qt 绑定，顺序为
`PySide6` → `PyQt6` → `PyQt5`，无需手动选择。

## 许可证

MIT License。使用前请确认仓库根目录已包含 `LICENSE` 文件。
