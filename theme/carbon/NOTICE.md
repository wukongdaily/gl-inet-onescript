# Carbon 主题再分发说明（NOTICE）

本目录内的安装包与安装脚本**非本项目原创**，来自上游项目的官方 GitHub Releases，
仅为让国内路由器从自建 Gitea 快速安装而镜像存储。

## 出处

- 项目名称：luci-theme-carbon（LuCI 玻璃拟态主题）
- 上游仓库：https://github.com/mrjoechen/luci-theme-carbon
- 作者：@mrjoechen
- 镜像版本：v1.2.6（上游 tag `v1.2.6`）
- 许可证：Apache License 2.0（全文见本目录 [LICENSE](./LICENSE)）

## 本目录文件

| 文件 | 说明 |
|---|---|
| `carbon-install.sh` | 上游官方安装脚本，内嵌已签名 APK、IPK 与 Carbon 公钥，自动适配 opkg/apk |
| `luci-theme-carbon-1.2.6-r1.apk` | OpenWrt / ImmortalWrt 25.x、snapshot（apk 包管理器） |
| `luci-theme-carbon_1.2.6-r1_all.ipk` | OpenWrt / ImmortalWrt 23.05、24.10（opkg 包管理器） |
| `carbon-apk.pem` | Carbon APK 签名公钥（在 LuCI 中手动上传 APK 时需一次性导入） |
| `SHA256SUMS` | 上游发布的校验和，入库时已本地复核一致 |
| `LICENSE` | 上游 Apache-2.0 许可证全文 |

## 上游声明的第三方内容

- 品牌图标：[Simple Icons](https://simpleicons.org)（CC0 1.0）
- MAC 厂商前缀数据：IEEE Registration Authority MA-L registry
- 部件行为参考官方 `luci-theme-bootstrap`

## 更新方式

上游发新版后，从 https://github.com/mrjoechen/luci-theme-carbon/releases/latest
下载对应文件替换本目录内容，并同步更新脚本中的包文件名与本页版本号。
安装后的主题也内置「在线更新」功能（System → Carbon Theme Settings）。
