# stk: Terminal Send to Kindle for macOS

一个极简的命令行工具，把文件直接通过 Kindle for Mac 自带的 “Send to Kindle” 分享扩展发送到你的设备。

## 构建

```bash
swift build -c release
```

生成的可执行文件在 `.build/release/stk`。

## 用法

```bash
./.build/release/stk <文件路径> [更多文件...]
```

运行后会唤起 Send to Kindle 分享界面，选择目标设备/邮箱即可。程序会保持运行，等你完成或关闭分享窗口后自动退出。

## 先决条件

- 已安装并登录 Kindle for Mac（从 Mac App Store 安装）。  
- Kindle 的 “Send to Kindle” 分享扩展已启用（默认随 Kindle 安装）。如果提示找不到扩展，重新安装或在系统分享扩展中启用即可。
