#!/usr/bin/env bash
# 软件源清单。保持提交号固定，升级时逐个修改并测试。
# package_source 的三个参数依次为 OpenWrt 内的目录、GitHub 仓库和提交号。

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

    package_source package/other/helloworld fw876/helloworld c9525e69126d38eb9f117f2448a58678aa4eec7c  # v198.5
    package_source package/other/OpenClash vernesong/OpenClash e553e82e01c697aefbe1555261a503f425e00ccd
    package_source package/other/istore linkease/istore a97ace34f2da358a015b094d326bba2697697f2e
    package_source package/passwall/openwrt-passwall-packages Openwrt-Passwall/openwrt-passwall-packages 1ad22706a9377880628a6fd334c6a20298d1281e
    package_source package/passwall/openwrt-passwall Openwrt-Passwall/openwrt-passwall 9f703eb086befab2c980372ee7d000445baf825c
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

# 旧构建将核心放在额外克隆的 OpenClash 中。实际镜像用的是 LuCI feed 版本。
MIHOMO_URL=https://raw.githubusercontent.com/vernesong/OpenClash/84094883680e8bfe0580addfcb15734795db19a0/master/meta/clash-linux-arm64.tar.gz
MIHOMO_SHA256=aae510c46001b8784b1480be94c3c740db9b387e5419604abaafa4189cd99c6d
