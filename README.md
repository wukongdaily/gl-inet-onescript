# GL-iNet 系列路由器 一键工具箱
[![GitHub](https://img.shields.io/github/license/wukongdaily/gl-inet-onescript.svg?label=LICENSE&logo=github&logoColor=%20)](https://github.com/wukongdaily/gl-inet-onescript/blob/master/LICENSE)
![GitHub Stars](https://img.shields.io/github/stars/wukongdaily/gl-inet-onescript.svg?style=flat&logo=appveyor&label=Stars&logo=github)
![GitHub Forks](https://img.shields.io/github/forks/wukongdaily/gl-inet-onescript.svg?style=flat&logo=appveyor&label=Forks&logo=github)
[![YouTube](https://img.shields.io/badge/YouTube-123456?logo=youtube&labelColor=ff0000)](https://www.youtube.com/watch?v=YlhIdizH0hM)
[![Bilibili](https://img.shields.io/badge/Bilibili-123456?logo=bilibili&logoColor=fff&labelColor=fb7299)](https://www.bilibili.com/video/BV1GyqmBEEsq/)


## 🤔 这是什么？

该项目可以让GL-iNet旗下ARM64平台的路由器在不刷机情况下,一键变成iStoreOS最新风格。<br><br>
<img alt="Static Badge" src="https://img.shields.io/badge/MT3000-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=D94600"> 
<img alt="Static Badge" src="https://img.shields.io/badge/MT6000-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=ff9300">
<img alt="Static Badge" src="https://img.shields.io/badge/MT2500A-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=fffb0d"> 
<img alt="Static Badge" src="https://img.shields.io/badge/BE3600-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=07755a"> 
<img alt="Static Badge" src="https://img.shields.io/badge/BE6500-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=84dce5"> 
<img alt="Static Badge" src="https://img.shields.io/badge/BE9300-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=235ab8"> 
<img alt="Static Badge" src="https://img.shields.io/badge/BE14000-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=1f3a5f"> 
<img alt="Static Badge" src="https://img.shields.io/badge/MT3600BE-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=5e0774"> 
<img alt="Static Badge" src="https://img.shields.io/badge/MT5000-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=8d8ab9"> 
<img alt="Static Badge" src="https://img.shields.io/badge/Mudi7^E5800-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=316EE8"> 
<img alt="Static Badge" src="https://img.shields.io/badge/VB7200BE-0?style=flat-square&logoColor=8ABBD2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=862633"> 




<a href="https://wkdaily.cpolar.cn/01" target="_blank">
  <img src="https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main/assets/sponsor-banner.png"
       alt="请作者喝杯咖啡，支持项目持续更新"
       style="width:40%; height:auto;">
</a>

### 一键安装 (推荐)

下载并运行主脚本，会自动检测路由器型号：

```bash
sh -c "$(curl -fsSL https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main/main.sh)"
```

主脚本支持自动检测以下机型：
- GL-iNet BE-6500 / BE-9300 / BE-3600 / BE-14000
- GL-iNet MT-5000 / MT-3600
- GL-iNet Mudi 7 (GL-E5800)
- GL-iNet VB7200BE 云帆V7
- GL-iNet MT-2500A / MT-3000 / MT-6000
- OP24 固件专用脚本
- OP25 固件专用脚本


### 菜单功能一览

运行脚本后进入交互菜单，不同机型/固件的菜单项略有差异，目前包含：

| 菜单项 | 说明 |
|---|---|
| 一键安装风格化 | 一次跑完全部步骤：LuCI 初始化、Argon 主题、iStore 商店、个性化辅助 UI、**软件安装器** |
| 安装软件安装器 | 即 `luci-app-run`。装好后在 LuCI「系统 → 软件安装器」直接上传并执行 `.run / .zip / .tar.gz / .ipk / .apk`，插件支持在线更新，不方便连 SSH 时尤其有用 |
| 安装 Carbon 主题 | 玻璃拟态风格主题（上游镜像，见下方鸣谢） |
| 安装 Argon 紫色主题 | 单独安装 / 切换 Argon 主题 |
| 安装 iStore 商店 | 没走一键安装时可单独安装应用商店 |
| 安装 istoreos 风格的首页和网络向导 | 替换为 iStoreOS 风格首页与网络向导（依赖 iStore） |
| 安装个性化 UI 辅助插件 | 来自 [@VMatrices](https://github.com/VMatrices) 的 glinjector |
| 安装文件管理器 / 隐藏首页非必要元素 / 设置风扇工作温度 / 自定义软件源 / 恢复出厂 | 按机型提供 |
| 更新脚本 | 自更新到仓库最新版本 |


## 📝 MT3000 OP24固件软件源配置

如果你升级到原厂4.8.3-op24，建议把默认软件源替换为阿里云：

```
src/gz core https://fw.gl-inet.cn/releases/v24.x/24.10.4/mediatek/filogic
src/gz base https://mirrors.aliyun.com/openwrt/releases/24.10.4/packages/aarch64_cortex-a53/base
src/gz luci https://mirrors.aliyun.com/openwrt/releases/24.10.4/packages/aarch64_cortex-a53/luci
src/gz packages https://mirrors.aliyun.com/openwrt/releases/24.10.4/packages/aarch64_cortex-a53/packages
src/gz routing https://mirrors.aliyun.com/openwrt/releases/24.10.4/packages/aarch64_cortex-a53/routing
src/gz telephony https://mirrors.aliyun.com/openwrt/releases/24.10.4/packages/aarch64_cortex-a53/telephony
```

---

## 📊 关于匿名使用统计

为了了解有多少人在用、用的是什么机型，本脚本在运行时会产生**匿名统计**，透明说明如下：

- **设备标识**：首次运行在本地生成一段随机摘要（基于网卡 MAC + 时间戳的哈希），仅用于区分「有多少台设备」，**不含你的姓名、账号或任何个人信息**。
- **机型 / 时区**：脚本会在下载子脚本时附带机型和路由器自身时区（粗粒度，仅用于功能分布统计）。
- 以上信息仅以查询参数形式随脚本下载记录在你的自建 Gitea 访问日志中，**不存入任何第三方数据库**。

如果你不希望参与统计，可在运行前删除本地标识文件（`/etc/gl-toolbox.uid` 与 `/tmp/gl-toolbox.uid`），设备将以无标识状态运行。

---

## 🙏 鸣谢与第三方组件

本工具箱在开发与集成过程中参照、使用了以下开源项目与插件，衷心感谢各位作者：

| 类别 | 项目 / 作者 | 在本工具箱中的用途 |
|---|---|---|
| 引用项目 | [iStore 应用商店](https://github.com/linkease/istore)（linkease） | 应用商店与文件管理器等能力 |
| 引用项目 | [iStoreOS](https://site.istoreos.com) | 整体风格与生态来源 |
| 主题 | [luci-theme-argon](https://github.com/jerrykuku/luci-theme-argon)（jerrykuku） | 一键风格化中的 Argon 紫色主题 |
| 主题 | [luci-theme-carbon](https://github.com/mrjoechen/luci-theme-carbon)（mrjoechen） | 菜单「安装Carbon主题」，玻璃拟态风格 |
| 插件 | [@VMatrices](https://github.com/VMatrices) | 个性化 UI 辅助插件（glinjector） |
| 插件 | [VedioTalk](https://xz.vumstar.com/) | 高级卸载插件 |

### Carbon 主题的再分发说明

仓库 `theme/carbon/` 内的安装包与安装脚本**非本项目原创**，取自上游官方 Releases 仅为方便国内设备从自建 Gitea 快速安装：

- 上游仓库：[mrjoechen/luci-theme-carbon](https://github.com/mrjoechen/luci-theme-carbon) ｜ 许可证：**Apache License 2.0**（全文见 `theme/carbon/LICENSE`）
- 镜像版本：**v1.2.6**，已按上游 `SHA256SUMS` 校验一致，详见 [`theme/carbon/NOTICE.md`](theme/carbon/NOTICE.md)
- 上游另包含：[Simple Icons](https://simpleicons.org) 品牌图标（CC0 1.0）、IEEE MA-L 的 MAC 厂商前缀数据

## 🔗 相关链接

- 作者导航站：https://wukongdaily.github.io
- 社区推荐（未集成，仅供延伸阅读）：[gl-inet-mt3000-openclash-switch —— MT3000 开关快捷定制](https://github.com/parentalclash/gl-inet-mt3000-openclash-switch)
