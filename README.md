# 红米 AX6000 · U-Boot 110M OpenWrt 云编译

**Fork 到自己的 GitHub 账号，就能用 Actions 编译专属固件。** 默认 Full 配置内置 20 个 LuCI 应用和 3 套主题，涵盖 PassWall、OpenClash、AdGuard Home、SmartDNS、iStore 和 MTK 硬件加速。固件可以接入自己的 GitHub Release，在路由器的 LuCI 页面检查和安装更新。

[Fork 项目](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/fork) · [下载固件](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/releases) · [查看构建记录](https://github.com/lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate/actions/workflows/ax6000.yml) · [自定义插件](configs/redmi_ax6000)

| 设备 | 系统版本 | 默认管理地址 | 固件标签 |
| --- | --- | --- | --- |
| 红米 AX6000（MediaTek MT7986，U-Boot 110 MiB UBI 布局） | ImmortalWrt 21.02（`hanwckf/immortalwrt-mt798x`） | `192.168.3.10` | `Full` |

## 默认内置的 20 个 LuCI 应用

| 用途 | 应用 |
| --- | --- |
| 代理与 DNS | PassWall、OpenClash、SmartDNS、AdGuard Home |
| 路由与无线 | MTK Wi-Fi 配置、TurboACC MTK 硬件加速、防火墙 |
| 网络与设备诊断 | 网络测速（Netspeedtest）、互联网连通性检测（Internet Detector）、温度监控（Temp Status） |
| 文件与软件包 | AList、iStore 应用商店、软件包管理（OPKG）、IPK 上传（File Transfer） |
| 系统维护 | AutoUpdate 固件更新、高级设置（Advanced）、计划任务（Task Plan）、网页终端（ttyd）、微信推送（WeChat Push） |
| 界面外观 | Argon 主题设置（Argon Config） |

- **PassWall** 内置 Xray 和 Shadowsocks Rust 客户端，可用 VLESS（含 REALITY）、Shadowsocks（SS）和 SOCKS5 节点。
- **OpenClash** 的 LuCI 页面随固件安装。Mihomo 可在 OpenClash 中下载，也可从完整 Actions 产物安装独立的 `openclash-mihomo` 软件包。
- **AdGuard Home** 内置核心，默认关闭服务，可按需在 LuCI 启用。
- **主题**包括 Argon、Bootstrap Mod 和 Bootstrap。

构建也提供可选插件。想加入 Tailscale、Lucky、Netdata、rclone、京东签到、MTK 限速（EQOS）、UPnP、SSR Plus+、在线用户或自动重启，可在 [固件配置](configs/redmi_ax6000) 中选择。PowerOff、WrtBwmon 和阿里云盘 WebDAV 的软件源会在选中后拉取。

## 官方上游与版本

截至 2026-11-29，PassWall 锁定官方主分支最新提交，下表其余版本对应各项目当时的最新稳定版。Actions 按固定提交和版本构建，升级时可单独更新锁定项。

| 组件 | 当前构建使用的版本和来源 |
| --- | --- |
| PassWall | `26.11.23`，直接取自 [PassWall 官方源码](https://github.com/Openwrt-Passwall/openwrt-passwall/tree/9f703eb086befab2c980372ee7d000445baf825c)，核心配方来自 [官方 packages 仓库](https://github.com/Openwrt-Passwall/openwrt-passwall-packages) |
| OpenClash | [官方源码 v0.48.002](https://github.com/vernesong/OpenClash/releases/tag/v0.48.002) |
| Mihomo | [官方 ARM64 预编译版 v1.19.34](https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.34)，构建为独立 IPK |
| Xray | [XTLS 官方源码 v26.11.9](https://github.com/XTLS/Xray-core/releases/tag/v26.11.9) |
| Shadowsocks Rust | [官方 ARM64 musl 预编译版 v1.25.0](https://github.com/shadowsocks/shadowsocks-rust/releases/tag/v1.25.0) |
| ChinaDNS-NG | [官方 ARM64 预编译版 2025.08.09](https://github.com/zfl9/chinadns-ng/releases/tag/2025.08.09) |
| AdGuard Home | [官方核心源码 v1.0.0](https://github.com/AdguardTeam/AdGuardHome/releases/tag/v1.0.0)，LuCI 页面来自 [Hyy2001X/AutoBuild-Packages](https://github.com/Hyy2001X/AutoBuild-Packages) |

iStore 使用 [iStore 上游](https://github.com/istoreos/istore)，AutoUpdate 来自 [Hyy2001X/AutoBuild-Packages](https://github.com/Hyy2001X/AutoBuild-Packages)。网络测速、高级设置和计划任务来自 sirpdboy，连通性检测和温度监控来自 gSpotx2f。SmartDNS、AList、微信推送及基础 LuCI 应用来自锁定的 ImmortalWrt 21.02 软件源。 [完整软件源清单](scripts/sources.sh)

## Fork 后快速编译

1. 点击 **Fork**。在自己的仓库打开 **Actions**，根据页面提示启用工作流。
2. 选择 **红米 AX6000 固件 → Run workflow**，分支选 `main`。默认参数即可构建 Full 版，也可指定默认 LAN 地址和固件标签。
3. `main` 分支的 Full 构建成功后，默认在自己仓库的 **Releases** 生成一条带日期和构建号的发布记录。试编译时可取消勾选 **将 main 分支的 Full 固件发布到 Releases**。

启用定时工作流后，每周三北京时间 09:00 在默认分支构建，实际启动时间由 GitHub Actions 调度。完整 IPK 软件包和构建清单可从该次运行的 **Artifacts → `ax6000-bin-日期`** 下载。

| 想调整什么 | 修改位置 |
| --- | --- |
| 插件、驱动与固件功能 | [configs/redmi_ax6000](configs/redmi_ax6000)。`=y` 内置，`=m` 编译为独立包，`# … is not set` 关闭。 |
| 外部软件源与锁定版本 | [scripts/sources.sh](scripts/sources.sh) |
| 构建步骤或 21.02 兼容处理 | [scripts/build.sh](scripts/build.sh) 和 [兼容补丁](patches/luci-21.02.patch) |
| 构建时间与上传选项 | [GitHub Actions 工作流](.github/workflows/ax6000.yml) |

## 在 Releases 选择固件

| 文件名结尾 | 用途 |
| --- | --- |
| `squashfs-factory.bin` | 首次安装或恢复。确认已有匹配的 U-Boot 110 MiB 布局后，从 U-Boot 恢复网页刷入。 |
| `squashfs-sysupgrade.bin` | 已运行相同布局的 OpenWrt 时，在 LuCI 的系统升级页面使用。 |
| `initramfs-kernel.bin` | 在支持 RAM 启动的引导环境中临时启动，用于调试或救援。 |
| `sha256sums` | 校验以上三个镜像的下载文件。 |

刷写前请核对设备型号和分区布局。原厂布局迁移需先按引导项目说明准备。 [红米 AX6000 的 U-Boot 布局说明](https://cmi.hanwckf.top/p/mt798x-uboot-usage/#红米ax6000多种分区布局固件兼容性)

## 在 LuCI 接收自己 Fork 的更新

构建会将当前 GitHub 仓库地址写入固件。LuCI 的 AutoUpdate 按设备和固件标签匹配该仓库的 `AutoUpdate` Release，可手动检查，也可设置定时更新。

如需开放路由器内更新，在自己仓库的 **Settings → Secrets and variables → Actions → Variables** 中创建 `AUTOUPDATE_ENABLED=true`。每周构建会更新 `AutoUpdate` Release，手动构建时也可勾选 **发布到 AutoUpdate**。已经发布 `AutoUpdate` 的仓库会保留其 Latest 标记，其他 Full 固件可在 **Releases** 列表按构建记录下载。

从其他仓库的兼容固件迁移时，可在原固件的 AutoUpdate 设置里改成自己的仓库地址，或用 LuCI 手动升级一次。如果保留配置后仍查询原仓库，请核对 AutoUpdate 的自定义仓库设置。

## 上游与致谢

固件基于 [hanwckf/immortalwrt-mt798x](https://github.com/hanwckf/immortalwrt-mt798x) 的 `openwrt-21.02`，通过 [固定版本的源码 Fork](https://github.com/lgfyxx1/immortalwrt-mt798x/tree/ax6000-baseline) 获取。保留原项目 AutoBuild 定制文件及其 [MIT 许可](LICENSE.autobuild)。原构建工作流参考 [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)。
