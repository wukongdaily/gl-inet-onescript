# GL-iNet 系列路由器 一键iStoreOS风格化脚本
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
<img alt="Static Badge" src="https://img.shields.io/badge/MT3600BE-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=5e0774"> 
<img alt="Static Badge" src="https://img.shields.io/badge/MT5000-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=8d8ab9"> 
<img alt="Static Badge" src="https://img.shields.io/badge/Mudi7^E5800-0?style=flat-square&logoColor=8A2BE2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=316EE8"> 
<img alt="Static Badge" src="https://img.shields.io/badge/VB7200BE-0?style=flat-square&logoColor=8ABBD2&label=%E5%9E%8B%E5%8F%B7&labelColor=000000&color=862633"> 




<a href="https://wkdaily.cpolar.top/01" target="_blank">
  <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png"
       alt="Buy Me A Coffee"
       style="width:20%; height:auto;">
</a>

### 一键安装 (推荐)

下载并运行主脚本，会自动检测路由器型号：

```bash
sh -c "$(curl -fsSL https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main/main.sh)"
```

主脚本支持自动检测以下机型：
- GL-iNet BE-6500 / BE-9300 / BE-3600
- GL-iNet MT-5000 / MT-3600
- GL-iNet Mudi 7 (GL-E5800)
- GL-iNet VB7200BE 云帆V7
- GL-iNet MT-2500A / MT-3000 / MT-6000
- OP24 固件专用脚本
- OP25 固件专用脚本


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

## 📁 项目结构

```
gl/
├── main.sh              # 主入口脚本
├── lib/
│   └── lib-common.sh    # 公共函数库
├── be6500.sh            # BE6500专用脚本
├── be9300.sh            # BE9300专用脚本
├── be3600.sh            # BE3600专用脚本
├── mt5000.sh            # MT5000专用脚本
├── mt3600.sh            # MT3600专用脚本
├── mudi7.sh             # Mudi 7 (GL-E5800)专用脚本
├── gl-inet.sh           # MT2500/3000/6000通用脚本
├── gl-inet-op24.sh      # OP24固件专用脚本
└── mt-3000/
    └── mt3000.sh        # MT3000换分区助手
```

---

## 📊 关于匿名使用统计

为了了解有多少人在用、用的是什么机型，本脚本在运行时会产生**匿名统计**，透明说明如下：

- **设备标识**：首次运行在本地生成一段随机摘要（基于网卡 MAC + 时间戳的哈希），仅用于区分「有多少台设备」，**不含你的姓名、账号或任何个人信息**。
- **机型 / 时区**：脚本会在下载子脚本时附带机型和路由器自身时区（粗粒度，仅用于功能分布统计）。
- **省份（可选）**：为统计用户地域分布，脚本**首次运行时**会用你的设备向公共 IP 归属地查询服务 `ip-api.com` 发起**一次**匿名请求，仅取回一个省级代码（如 `GD`=广东）。**不上传 IP、不上传设备标识**；查不到或超时则自动跳过、不再重试，也不影响任何功能。
- 以上信息仅以查询参数形式随脚本下载记录在你的自建 Gitea 访问日志中，**不存入任何第三方数据库**。

如果你不希望参与统计，可在运行前删除本地标识文件（`/etc/gl-toolbox.uid` 与 `/tmp/gl-toolbox.uid`），或自行将 `main.sh` 中 `fetch_province_once` 一行注释掉。

---

## 🔗 相关链接

- 作者导航站：https://wukongdaily.github.io
- 项目赞助：https://wkdaily.cpolar.cn/01