# Proxy Setup — Dante SOCKS5 一键部署

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

在 Ubuntu/Debian 服务器上 3 分钟部署 Dante SOCKS5 代理。

## 快速开始

```bash
bash <(curl -s https://raw.githubusercontent.com/pkey9527-oss/proxy-setup/main/setup.sh)
```

自动检测服务器地区（国内/海外），带用户名密码认证。

## 手动配置

```bash
bash setup.sh [用户名] [密码] [端口]
# 默认: proxyuser / 随机密码 / 1080
```

## 客户端使用

代理软件填入：
- **IP**: 服务器公网 IP
- **端口**: 1080
- **类型**: SOCKS5
- **用户名/密码**: 安装脚本输出的凭据

## 原理

```
你的设备 → SOCKS5:1080 → 服务器 → 互联网
```

## License

MIT
