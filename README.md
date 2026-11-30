# sshterm · SSH xterm

参考 [fnpackup](https://github.com/snltty/fnpackup) 风格的网页 SSH 终端（Vue3 + Element Plus + xterm.js + Node ssh2），含飞牛 fnOS fpk 打包工程。

## 功能

- 连接配置、多标签 SSH、本机 Shell
- WebSocket + ssh2
- fnOS iframe 入口、大圆角 UI、侧栏可收缩
- 访问令牌鉴权：API 与 WebSocket 均需令牌，连接配置的凭据不再批量明文返回

## 开发

```bash
npm install && cd web && npm install && cd ..
npm run build:web && npm start
# http://localhost:1070
```

## 访问鉴权（v1.2.0 起）

除 `/api/health` 外，所有 API 与 WebSocket 均需访问令牌：

- 令牌优先取环境变量 `SSHTERM_TOKEN`；未设置时在数据目录自动生成 `token` 文件（权限 0600）
- 查看令牌：sshterm 启动日志会打印前 4 位提示，完整值见 `数据目录/token`
- API 调用方式：请求头 `Authorization: Bearer <token>`，或 URL 参数 `?token=<token>`
- WebSocket：`/ws/ssh?token=<token>`
- 网页端首次使用会弹框要求输入令牌，输入一次即保存

## fnOS

1. 应用中心安装 Node.js v22
2. 安装 release 下的 fpk
3. 启动后访问 `http://NAS-IP:1070/`

接口：`/api/health` `/api/self` `/api/profiles` `/api/profiles/:id/secret` `WS /ws/ssh`

仅内网使用，勿将 1070 暴露公网。连接配置中的密码与私钥保存在服务端 `data/profiles.json`（0600），请确保该目录仅受信进程可读。

> AI生成
