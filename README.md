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

默认清单对照 [旧项目的成功构建](https://github.com/lgfyxx1/AutoBuild-Actions-BETA/actions/runs/46141066087)。关键软件包的来源和基线版本如下：

| 软件 | 默认来源 | 基线版本 |
| --- | --- | --- |
| AutoUpdate | Hyy2001X/AutoBuild-Packages | LuCI 9，脚本 V6.10.6 |
| PassWall | Openwrt-Passwall/openwrt-passwall | 26.11.23 |
| Xray | Openwrt-Passwall/openwrt-passwall-packages | 26.11.9-1 |
| AList | ImmortalWrt 21.02 LuCI 和 packages feeds | AList 3.19.0-2 |
| SSR Plus+ | ImmortalWrt 21.02 LuCI feed | 187 |
| OpenClash | ImmortalWrt 21.02 LuCI feed | 0.45.141-beta |
| iStore | linkease/istore | 0.2.1-r1 |

保持 `CONFIG_XRAY_CORE_NAIVE` 关闭，以兼容当前工具链的 GCC 8.4。旧镜像的 OpenClash 插件未内置 Mihomo，使用原有的 LuCI 核心管理。新的插件版本请单独更新提交并试编译，通过后再发布。仅保留旧版本的仓库或旧 API 可能有功能限制。

旧配置中的 PowerOff 和 WrtBwmon 虽然写了 `=y`，基线固件实际没有打包这两个应用。本项目默认关闭它们，按需启用时会拉取相应的包。阿里云盘 WebDAV 也有独立可选来源。Netdata 和 rclone 来自 21.02 LuCI feed。

## 路由器内更新

默认固件包含 Hyy2001X 的 `luci-app-autoupdate`。在 LuCI 打开自动更新页面，可以手动检查，也可以配置定时更新。固件来自本项目同名 Release，按设备与标签识别。默认标签是 `Full`，自定义标签前请确认路由器的匹配设置。

上机验证前，工作流只上传 Actions 产物。确认可以推送给路由器后，在 **Settings → Secrets and variables → Actions → Variables** 将仓库变量 `AUTOUPDATE_ENABLED` 设为 `true`。届时每周构建会更新 [AutoUpdate Release](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/releases/tag/AutoUpdate)，手动构建可以勾选 **发布到 AutoUpdate**。

如果路由器当前运行的是旧仓库固件，它仍会查询旧仓库。要迁移，先确认设备与分区兼容，再在旧固件的 AutoUpdate 设置里改为本仓库地址，或通过 LuCI 手动升级一次。保留配置升级后，如果仍查询旧仓库，检查 AutoUpdate 的自定义仓库设置。

## 和旧构建对照

手动运行时勾选 **与 2026-11-28 基线比较**，会检查源码版本、feeds、有效配置及固件内软件包版本。基线清单来自旧构建的完整 bin 成品。`sources.buildinfo` 记录本次使用的外部源码提交。新版固件写入本仓库地址和当前构建日期，因此完整镜像的 SHA-256 会随构建变化。

保留原项目 AutoBuild 定制文件及其 [MIT 许可](LICENSE.autobuild)。旧构建工作流注明参考 [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)。
