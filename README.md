# 红米 AX6000 OpenWrt 云编译

本项目使用 [hanwckf/immortalwrt-mt798x](https://github.com/hanwckf/immortalwrt-mt798x) 的 `openwrt-21.02`，通过 [本账号的源码 fork](https://github.com/lgfyxx1/immortalwrt-mt798x/tree/ax6000-baseline) 获取固定版本。构建目标是 `xiaomi_redmi-router-ax6000`（MediaTek MT7986）。默认管理地址为 `192.168.3.10`。

## 手动编译

1. 打开 [Actions → 红米 AX6000 固件](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/actions/workflows/ax6000.yml)。
2. 点 **Run workflow** 并选择 `main`。使用默认参数即可试编译。
3. 完成后，从 **Artifacts** 下载固件。普通升级使用 `ax6000-firmware-日期` 中的 sysupgrade。需要 factory 或 initramfs 时，查阅完整 `ax6000-bin-日期` 的 `targets/mediatek/mt7986`。刷写前核对设备与现有分区布局。

北京时间每周三 09:00 自动在 `main` 编译并上传 Actions 产物。GitHub 的定时任务可能延迟。也可以发送类型为 `build-ax6000` 的 `repository_dispatch` 生成构建产物。

## 日常维护

| 要改什么 | 改哪里 |
| --- | --- |
| 插件开关、驱动和固件选项 | [configs/redmi_ax6000](configs/redmi_ax6000)。`=y` 打进固件，`=m` 编译为独立包，`# … is not set` 关闭。 |
| 第三方仓库或版本 | [scripts/sources.sh](scripts/sources.sh)。通常只需要修改对应仓库的提交号。 |
| 编译步骤 | [scripts/build.sh](scripts/build.sh)。依次准备配置、编译、打包。 |
| 定时、上传选项和临时参数 | [ax6000.yml](.github/workflows/ax6000.yml)。 |

## LuCI 与软件源

| 来源 | 插件或核心 |
| --- | --- |
| 固定的 ImmortalWrt 21.02 LuCI feed | SmartDNS 管理页面、微信推送、AList、网页终端、文件传输、防火墙、软件包管理 |
| 固定的 ImmortalWrt 21.02 packages feed | SmartDNS、AdGuard Home 核心、Tailscale 核心的构建配方 |
| 项目已接入的第三方源 | Hyy2001X 的 AutoUpdate、AdGuard Home 页面，PassWall 与其依赖，OpenClash，iStore |
| [软件源清单](scripts/sources.sh) 中新增的第三方源 | 网络测速、连通性检测、温度监控、Tailscale 页面、Lucky、高级设置、计划任务、京东签到 |

[兼容补丁](patches/luci-21.02.patch) 将 Tailscale 核心更新为 1.104.7，使用 iptables 配合 21.02 的防火墙。温度监控使用支持 21.02 的 Lua 版，通过内核 thermal/hwmon 接口读取温度。AdGuard Home 默认关闭并使用固件内置的 1.0.0 核心，可在设置时决定怎样接入现有 DNS。Lucky 默认关闭。京东签到默认关闭自动执行和自动更新，启用前应使用自己的账号在路由器上实测签到。

OpenClash 使用上游 0.48.002。LuCI 页面随固件安装，ARM64 Mihomo 1.19.34 编译为独立的 `openclash-mihomo` 软件包，可从完整 bin 构建产物安装，也可在 OpenClash 里下载核心。这为 110M 镜像留出空间。PassWall 使用固定的官方仓库快照 26.11.23，Xray 使用 26.11.9，Shadowsocks Rust 使用支持透明转发的官方 ARM64 musl 版 1.25.0，ChinaDNS-NG 使用 2025.08.09。Xray 的 Naive 出站保持关闭，以兼容 GCC 8.4。两套透明代理按各自配置管理 DNS 和防火墙规则，单独启用时分别验证。

默认关闭自动重启、在线用户、SSR Plus+ 和 UPnP。PowerOff、WrtBwmon 和阿里云盘 WebDAV 按需拉取。Netdata 和 rclone 来自 21.02 LuCI feed。

## 路由器内更新

默认固件包含 Hyy2001X 的 `luci-app-autoupdate`。在 LuCI 打开自动更新页面，可以手动检查，也可以配置定时更新。固件来自本项目同名 Release，按设备与标签识别。默认标签是 `Full`，自定义标签前请确认路由器的匹配设置。

上机验证前，工作流只上传 Actions 产物。确认可以推送给路由器后，在 **Settings → Secrets and variables → Actions → Variables** 将仓库变量 `AUTOUPDATE_ENABLED` 设为 `true`。届时每周构建会更新 [AutoUpdate Release](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/releases/tag/AutoUpdate)，手动构建可以勾选 **发布到 AutoUpdate**。

如果路由器当前运行的是旧仓库固件，它仍会查询旧仓库。要迁移，先确认设备与分区兼容，再在旧固件的 AutoUpdate 设置里改为本仓库地址，或通过 LuCI 手动升级一次。保留配置升级后，如果仍查询旧仓库，检查 AutoUpdate 的自定义仓库设置。

## 和旧构建对照

验证历史原配置时，可勾选 **与 2026-11-28 基线比较**。该选项检查源码版本、feeds、有效配置及固件内软件包版本。使用更新后的插件清单编译时保持该选项关闭。基线清单来自旧构建的完整 bin 成品。`sources.buildinfo` 记录本次使用的外部源码提交。新版固件写入本仓库地址和当前构建日期，因此完整镜像的 SHA-256 会随构建变化。

保留原项目 AutoBuild 定制文件及其 [MIT 许可](LICENSE.autobuild)。旧构建工作流注明参考 [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)。
