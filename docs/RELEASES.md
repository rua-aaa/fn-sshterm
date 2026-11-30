# Releases / 安装包

最新版本：[Releases v1.2.0](https://github.com/rua-aaa/fn-sshterm/releases/tag/v1.2.0)（安全与稳定性更新，含访问令牌鉴权）。

## v1.2.0 多架构

| 文件 | platform | 适用 |
| --- | --- | --- |
| [sshterm-1.2.0-all.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.2.0/sshterm-1.2.0-all.fpk) | all | 通用，推荐 |
| [sshterm-1.2.0-x86.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.2.0/sshterm-1.2.0-x86.fpk) | x86 | x86_64 NAS |
| [sshterm-1.2.0-arm.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.2.0/sshterm-1.2.0-arm.fpk) | arm | arm64 NAS |

### v1.2.0 变更

- **安全**：访问令牌鉴权（API + WebSocket，除 `/api/health` 外全部接口）；连接配置的密码/私钥不再批量明文返回；`profiles.json` 与令牌文件落盘收紧 0600
- **修复**：终端输出改二进制透传（修复中文/emoji 偶发乱码）；resize 不再向本地 shell 注入命令；2FA 多提示场景不再把密码当验证码发送；编辑配置不再意外清空已存凭据
- **工程**：GitHub Actions CI、lockfile 提交、移除 fpk 工程冗余副本

### v1.2.0 升级须知

**首次使用需输入访问令牌**：令牌见 sshterm 启动日志（打印前 4 位提示）、数据目录 `token` 文件，或由 `SSHTERM_TOKEN` 环境变量指定；输入一次即保存。已保存的 `profiles.json` 升级兼容。

## v1.1.0

| 文件 | platform | 适用 |
| --- | --- | --- |
| [sshterm-1.1.0-all.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.1.0/sshterm-1.1.0-all.fpk) | all | 通用，推荐 |
| [sshterm-1.1.0-x86.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.1.0/sshterm-1.1.0-x86.fpk) | x86 | x86_64 NAS |
| [sshterm-1.1.0-arm.fpk](https://github.com/rua-aaa/fn-sshterm/releases/download/v1.1.0/sshterm-1.1.0-arm.fpk) | arm | arm64 NAS |

## 旧版本

| 文件 | 说明 |
| --- | --- |
| sshterm-1.0.9-ui.fpk | 大圆角 UI、侧栏收缩 |
| sshterm-1.0.8-root.fpk | root 本机 Shell |

## 安装

1. 应用中心安装 **Node.js v22**
2. 手动安装对应架构的 fpk
3. 应用中心 **启动** SSH Terminal
4. 浏览器打开 `http://NAS-IP:1070/`，或桌面图标

依赖为 `ignore-scripts` 纯 JS + 系统 `nodejs_v22`，不依赖 Docker。

> AI生成
