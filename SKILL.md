---
name: antigravity-clash-launcher
description: 在 macOS 创建可双击的 Google Antigravity 专用 Clash 代理启动器，适用于希望关闭 TUN 后仍能使用 Antigravity 的用户。
---

在目标 Mac 上取得本仓库的完整文件。从仓库根目录运行以下步骤。仅安装 Skill 不会创建启动器。

1. 确认用户已打开 Clash Verge Rev，已安装 Google Antigravity 桌面版。用 `sh scripts/install.sh --check` 检查应用、端口和 Google HTTPS 代理连通性。默认读取 Clash Verge Rev 生效配置中的 mixed-port。对于自定义端口或应用位置，用环境变量 `CLASH_PORT`、`ANTIGRAVITY_APP` 指定本机实际值。请勿展示完整代理配置或订阅信息。
2. 用户要求安装时，运行 `sh scripts/install.sh`。成功后校验已安装的 app 签名，告诉用户实际路径。脚本拒绝覆盖已有同名应用。若已存在，检查其 bundle ID 和 ClashPort 以确认是否已配置；遇到不一致应保留现有文件，说明差异。
3. 请用户保存工作并退出正在运行的原版，再双击新入口。保持 Clash 运行，在 TUN 关闭时用 Antigravity 完成一次真实对话。报告时区分“代理端口测试成功”和“应用实际收到回复”。安装、验证和卸载均不需要调整系统代理、DNS、TUN 或订阅规则。
