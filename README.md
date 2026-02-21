<div align="center">

# 🛡 IPSentry · IP 哨兵

**一键检测 VPS/服务器 IP 质量、流媒体解锁、AI 平台访问能力**

[![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE)
[![Stars](https://img.shields.io/github/stars/ryantryor/IPSentry?style=for-the-badge&color=yellow)](https://github.com/ryantryor/IPSentry/stargazers)
[![Issues](https://img.shields.io/github/issues/ryantryor/IPSentry?style=for-the-badge)](https://github.com/ryantryor/IPSentry/issues)
[![WeChat](https://img.shields.io/badge/公众号-禾急君-07C160?style=for-the-badge&logo=wechat&logoColor=white)](https://weixin.qq.com)

</div>

---

> **IPSentry**（IP哨兵）是一款专为 VPS 用户打造的 **IP 质量综合检测工具**，比同类脚本更快、更美观、更全面。
> 支持中英双语输出，无需任何配置，一条命令即可完成检测。

---

## ✨ 功能特性

| 功能 | 描述 |
|------|------|
| 🔍 **IP 风险评分** | 整合 IPQS、Scamalytics、ipapi 三大风险数据库，并行检测极速出结果 |
| 📺 **流媒体解锁** | 检测 Netflix · Disney+ · YouTube Premium · TikTok |
| 🤖 **AI 平台访问** | 检测 ChatGPT / OpenAI 是否可正常访问 |
| 📧 **邮件端口** | 检测 Port 25 是否开放，DNS 黑名单状态 |
| ⚡ **并行检测** | 多项检测同时进行，比传统脚本快 **3倍以上** |
| 🌐 **中英双语** | 所有输出均提供中英双语，适合国内外用户 |
| 🎨 **精美界面** | 彩色终端输出 + ASCII Logo + 对齐表格 |
| ⚠️ **智能提醒** | Fraud Score 超出阈值时自动给出 IP 优化建议 |

---

## 🚀 快速开始

### 一键运行（推荐）

```bash
bash <(curl -sL https://raw.githubusercontent.com/ryantryor/IPSentry/main/ipsentry.sh)
```

### 手动下载运行

```bash
# 下载脚本
wget -O ipsentry.sh https://raw.githubusercontent.com/ryantryor/IPSentry/main/ipsentry.sh

# 添加执行权限
chmod +x ipsentry.sh

# 运行
./ipsentry.sh
```

### 系统要求

- **OS**: Ubuntu 18+ / Debian 9+ / CentOS 7+ / AlmaLinux 8+
- **依赖**: `curl`, `jq`（脚本会自动安装）
- **权限**: 普通用户即可，部分功能需要 root

---

## 📊 输出示例

```
════════════════════════════════════════════════════════════════════════
              IP Sentry · IP 哨兵检测报告 / IP Quality Report
════════════════════════════════════════════════════════════════════════

★ 基础信息 / Basic Information
──────────────────────────────────────────────────────────────────────
  IP Address / IP 地址         xxx.xxx.xxx.xxx
  ISP / 运营商                 AS25820 IT7 Networks Inc
  Location / 位置              Los Angeles, California, US
  Timezone / 时区              America/Los_Angeles

★ 风险评分 / Risk Score
──────────────────────────────────────────────────────────────────────
  IPQS Fraud Score             [██████░░░░░░░░░░░░░░░░░░░░░░░░]  18  ✅ 低风险/Low Risk
  Scamalytics Score            [████░░░░░░░░░░░░░░░░░░░░░░░░░░]  12

★ 流媒体 & AI 解锁 / Streaming & AI Unlock
──────────────────────────────────────────────────────────────────────
  Netflix                      ✓ 可用 [US]
  YouTube Premium              ✓ Premium [US]
  Disney+                      ✓ 可用/Available
  ChatGPT / OpenAI             ✓ 可访问 [US]
```

---

## ⚠️ IP 风险说明

| Fraud Score | 风险等级 | 建议 |
|------------|---------|------|
| 0 ~ 30     | ✅ 低风险 | 正常使用 |
| 30 ~ 74    | ⚠️ 中风险 | 部分平台可能限制 |
| 75 ~ 89    | 🔴 高风险 | 建议更换 IP |
| 90+        | 💀 极高风险 | 强烈建议更换 |

> 当检测到 IP 风险过高或 ChatGPT 无法访问时，脚本会**自动提示**推荐的优质 IP 方案。

---

## 🛒 推荐优质 VPS（已测试）

| 服务商 | 特点 | 链接 |
|--------|------|------|
| 🏆 **搬瓦工 BandwagonHost** | 老牌稳定，CN2 GIA/日本原生 IP，适合长期使用 | [点击购买](https://bandwagonhost.com/aff.php?aff=80854) |
| ⚡ **RackNerd** | 高性价比，多机房，年付套餐超值 | [点击购买](https://my.racknerd.com/aff.php?aff=18441) |

> 以上均为亲测可用的稳定服务商，通过上方链接购买可支持本项目持续更新 🙏

---

## 🔧 脚本架构

```
IPSentry/
├── ipsentry.sh          # 主检测脚本
├── README.md            # 项目说明
└── LICENSE              # MIT 许可证
```

**设计原则：**
- ✅ 并行检测，减少等待时间
- ✅ 自动安装依赖，开箱即用
- ✅ 仅保留主流系统兼容（Ubuntu/Debian/CentOS）
- ✅ 代码简洁，注释清晰，易于二次开发

---

## 📬 联系与支持

- **微信公众号**：搜索 `禾急君`（获取更多 VPS 教程和节点推荐）
- **问题反馈**：[提交 Issue](https://github.com/ryantryor/IPSentry/issues)
- **Star 一下**：如果对你有帮助，请点一个 ⭐ 支持作者！

---

## 📄 开源协议

本项目基于 [MIT License](LICENSE) 开源。

部分检测逻辑参考自 [xykt/IPQuality](https://github.com/xykt/IPQuality)，感谢原作者。

---

<div align="center">

**Made with ❤️ by 禾急 | 关注公众号「禾急君」获取更多技术干货**

</div>
