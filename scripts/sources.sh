#!/usr/bin/env bash
# 软件源清单。保持提交号固定，升级时逐个修改并测试。
# package_source 的参数依次为 OpenWrt 内的目录、GitHub 仓库、提交号和可选子目录。

OPENWRT_REPO=lgfyxx1/immortalwrt-mt798x
OPENWRT_BRANCH=ax6000-baseline  # 上游 openwrt-21.02 的基线快照
OPENWRT_COMMIT=740103d655bcee6da7bc3b49b1cfdfdee4cd5bb6

# 格式为上游 feeds.conf.default，^ 后面是固定提交号。
OPENWRT_FEEDS='src-git-full packages https://github.com/immortalwrt/packages.git^e09f3c7d1903cfe7f523e209ab3ec778013ba309
src-git-full luci https://github.com/immortalwrt/luci.git^5829eabba50ec0afa17d2ee486bc90dc15180c34
src-git-full routing https://github.com/openwrt/routing.git^a9e43101bb726070cbf81b6225fc0625f4a4a5e5
src-git-full telephony https://github.com/openwrt/telephony.git^920fbc5c0a2e4badf51bceff42e9a1e3eb693462'

add_packages() {
    package_source package/other/AutoBuild-Packages Hyy2001X/AutoBuild-Packages 276d594e7ed7d3d3e3bf572ff0334ace300f2645
    package_source feeds/packages/lang/golang sbwml/packages_lang_golang a7942fbbc78a482c32b71bfee659d2327570ea33  # 27.x

    package_source package/other/helloworld fw876/helloworld 4f7eaaf740a5cffd683b203d5d61ac80a0a091a8
    package_source package/other/OpenClash vernesong/OpenClash e553e82e01c697aefbe1555261a503f425e00ccd  # v0.48.002
    package_source package/other/istore linkease/istore a97ace34f2da358a015b094d326bba2697697f2e
    package_source package/passwall/openwrt-passwall-packages Openwrt-Passwall/openwrt-passwall-packages 1ad22706a9377880628a6fd334c6a20298d1281e
    package_source package/passwall/openwrt-passwall Openwrt-Passwall/openwrt-passwall 9f703eb086befab2c980372ee7d000445baf825c  # 26.11.23

    package_source package/other/netspeedtest sirpdboy/netspeedtest 0c936e9dd513b2915229871b088b85ca817f5083  # 5.2.1
    package_source package/other/internet-detector gSpotx2f/luci-app-internet-detector e265fcc8a9d9fd359f29fd0188ab2da3ce1438fa  # 1.7.4
    package_source package/other/luci-app-temp-status gSpotx2f/luci-app-temp-status 582f6d4c795d465388620bb2cd7bd123ec43cb7f  # 0.5.6, Lua
    package_source package/other/luci-app-tailscale asvow/luci-app-tailscale 534eb3f3acba24dac4e6fee9fa33049b004ef121  # v1.2.6
    package_source package/other/lucky gdy666/luci-app-lucky b07f65c28bb5fa3da1fea4b8af5ce24a1488e79a  # LuCI 3.0.0-31 / Lucky 3.5.0
    package_source package/other/luci-app-advanced sirpdboy/luci-app-advanced 6a5adf2c962e9130c973b038ffbc4e46fb018d17
    package_source package/other/taskplan sirpdboy/luci-app-taskplan babd67a496a592ad9bd625fbc08db804cff45ab9  # v3.0.0
    package_source package/other/jd-dailybonus OpenWrt-Actions/OpenWrt-Packages 967386ceaef81e218679c9477455fddedbf84730 luci-app-jd-dailybonus
}

add_optional_packages() {
    if requested luci-app-poweroff; then
        package_source package/optional/luci-app-poweroff esirplayground/luci-app-poweroff af21d4145f169bcbcf6fbfb30aeed5c927bf0fd3
    fi
    if requested luci-app-wrtbwmon; then
        package_source package/optional/luci-app-wrtbwmon brvphoenix/luci-app-wrtbwmon 71f8b145e023e425cebefe26b87a936f1505bb06
        package_source package/optional/wrtbwmon brvphoenix/wrtbwmon f82f9b393842d2113c3253a4902af50bfc757e1a
    fi
    if requested luci-app-aliyundrive-webdav; then
        package_source package/optional/aliyundrive-webdav messense/aliyundrive-webdav affeeda09a88c9fda18e82583cc02c275e4b932d  # v2.3.3
    fi
}

# 预装 OpenClash 默认使用的 ARM64 Mihomo 稳定核心。
MIHOMO_URL=https://github.com/MetaCubeX/mihomo/releases/download/v1.19.34/mihomo-linux-arm64-v1.19.34.gz
MIHOMO_SHA256=daaf78a6240a282cdfd75bcbf98fe321f6bd52765cc29e79f344191198f0b50f
