#!/usr/bin/env bash
set -euo pipefail

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source "$project/scripts/sources.sh"

target=xiaomi_redmi-router-ax6000
image_dir=bin/targets/mediatek/mt7986
image_prefix=immortalwrt-mediatek-mt7986-$target
work="${OPENWRT_DIR:-$project/openwrt}"
config="$project/configs/${CONFIG_NAME:-redmi_ax6000}"
repo="${GITHUB_REPOSITORY:-lgfyxx1/Xiaomi-Redmi-AX6000-Uboot-110M-Autoupdate}"
author=${repo%%/*}
github="https://github.com/$repo"
flag=${FIRMWARE_FLAG:-Full}
ip=${LAN_IP:-192.168.3.10}
date_code=${BUILD_DATE:-$(TZ=Asia/Shanghai date +%Y%m%d)}
display_date="${date_code:0:4}/${date_code:4:2}/${date_code:6:2}"
version="R21.02-$date_code"

fail() {
    printf '错误：%s\n' "$*" >&2
    exit 1
}

valid_ip() {
    [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
    local octet
    local -a octets
    IFS=. read -r -a octets <<< "$ip"
    for octet in "${octets[@]}"; do
        [[ $octet == 0 || $octet != 0* ]] && (( 10#$octet <= 255 )) || return 1
    done
}

validate_inputs() {
    [[ ${CONFIG_NAME:-redmi_ax6000} =~ ^[a-zA-Z0-9_-]+$ && -f $config ]] ||
        fail '配置文件须为 configs 目录中的文件名'
    [[ $repo =~ ^[a-zA-Z0-9-]+/[a-zA-Z0-9_.-]+$ ]] || fail 'GitHub 仓库名称无效'
    [[ $flag =~ ^[a-zA-Z0-9]+$ ]] || fail '固件标签只能使用英文字母和数字'
    [[ $date_code =~ ^[0-9]{8}$ ]] || fail 'BUILD_DATE 需为 YYYYMMDD'
    valid_ip || fail 'LAN IP 必须是有效的 IPv4 地址'
    grep -qx "CONFIG_TARGET_mediatek_mt7986_DEVICE_${target}=y" "$config" ||
        fail '请选择红米 AX6000 的配置'
}

requested() {
    grep -Eq "^CONFIG_PACKAGE_${1}=[ym]$" "$config"
}

package_source() {
    local path=$1 repository=$2 commit=$3 subdirectory=${4:-}
    [[ $commit =~ ^[a-f0-9]{40}$ ]] || fail "$repository 必须使用完整的 Git 提交号"
    printf '拉取 %s @ %s → %s\n' "$repository" "$commit" "$path"
    git init -q "$path"
    git -C "$path" remote add origin "https://github.com/$repository.git"
    if [[ -n $subdirectory ]]; then
        git -C "$path" sparse-checkout set --no-cone "/$subdirectory/"
    fi
    git -C "$path" fetch --no-tags --depth 1 origin "$commit"
    git -C "$path" checkout -q --detach FETCH_HEAD
    [[ $(git -C "$path" rev-parse HEAD) == "$commit" ]] || fail "$repository 提交不匹配"
    printf '%s\t%s\t%s\n' "$path" "$repository" "$commit" >> "$work/sources.buildinfo"
}

write_firmware_defaults() {
    local base=package/base-files/files
    local info=package/other/AutoBuild-Packages/autoupdate/files
    local update_version
    update_version=$(awk -F= '/^Version=/{print $2; exit}' "$info/bin/autoupdate")
    [[ -n $update_version ]] || fail '无法读取 AutoUpdate 版本'

    cat >> "$info/etc/autoupdate/default" <<DATA
Author=$author
Github=$github
TARGET_PROFILE=$target
TARGET_BOARD=mediatek
TARGET_SUBTARGET=mt7986
TARGET_FLAG=$flag
OP_VERSION=$version
OP_AUTHOR=hanwckf
OP_REPO=immortalwrt-mt798x
OP_BRANCH=openwrt-21.02

DATA

    # 与基线一致的固件附加文件和权限。
    install -D -m 0777 "$project/files/tools" "$base/bin/tools"
    install -D -m 0777 "$project/files/profile" "$base/etc/profile"
    install -D -m 0777 "$project/files/base-files-essential" "$base/lib/upgrade/keep.d/base-files-essential"
    install -D -m 0777 "$project/files/openwrt_release_immortalwrt" "$base/etc/openwrt_release"
    sed -i "s?ImmortalWrt?ImmortalWrt $flag @ $author [$display_date]?g" "$base/etc/openwrt_release"

    install -m 0777 "$project/files/banner" "$base/etc/banner"
    sed -i -e "s?By?By $author?g" \
        -e "s?Openwrt?Openwrt $version / AutoUpdate $update_version?g" \
        -e "s?Powered by AutoBuild-Actions?Powered by AutoBuild-Actions @ $flag?g" "$base/etc/banner"

    local network_config="$base/bin/config_generate"
    grep -Fq '192.168.1.1' "$network_config" || fail '上游 LAN 默认地址位置发生变化'
    sed -i "s/192\.168\.1\.1/$ip/g" "$network_config"
}

check_selections() {
    local symbol value
    while IFS='=' read -r symbol value; do
        grep -qx "$symbol=$value" .config ||
            fail "$symbol=$value 没有通过依赖解析，请检查软件源或依赖"
    done < <(awk -F= '$1 ~ /^CONFIG_PACKAGE_luci-app-[[:alnum:]-]+$/ && $2 ~ /^[ym]$/ {print}' "$config")
    grep -qx "CONFIG_TARGET_mediatek_mt7986_DEVICE_${target}=y" .config ||
        fail '配置解析后目标设备不是红米 AX6000'
    if grep -qx 'CONFIG_XRAY_CORE_NAIVE=y' .config; then
        fail 'AX6000 GCC 8.4 不支持 Xray Naive/Cronet，请在配置中关闭'
    fi
}

prepare() {
    [[ ! -e $work ]] || fail "工作目录已存在，请使用空路径：$work"
    # 稀疏对象克隆会改变 Git 自动选择的缩写长度，沿用基线的 10 位版本后缀。
    git clone --config core.abbrev=10 --filter=blob:none --single-branch --branch "$OPENWRT_BRANCH" \
        "https://github.com/$OPENWRT_REPO.git" "$work"
    cd -- "$work"
    [[ $(git rev-parse HEAD) == "$OPENWRT_COMMIT" ]] || fail '源码分支与清单提交不一致'
    printf '%s\t%s\t%s\n' openwrt "$OPENWRT_REPO" "$OPENWRT_COMMIT" > sources.buildinfo
    printf '%s\n' "$OPENWRT_FEEDS" > feeds.conf

    ./scripts/feeds update -a
    ./scripts/feeds install -a
    cp -- "$config" .config
    make defconfig
    cp -- "$config" .config

    # 移除同名的旧配方，保证 OpenClash、PassWall 及其兼容核心来自固定的第三方源。
    rm -rf -- feeds/packages/lang/golang \
        package/feeds/packages/{xray-core,xray-plugin,chinadns-ng,dns2socks,shadowsocks-rust} \
        feeds/packages/net/{xray-core,xray-plugin,chinadns-ng,dns2socks,shadowsocks-rust} \
        package/feeds/luci/{luci-app-passwall,luci-app-openclash} \
        feeds/luci/applications/{luci-app-passwall,luci-app-openclash}
    add_packages
    add_optional_packages
    install -D -m 0644 "$project/packages/openclash-mihomo/Makefile" package/other/openclash-mihomo/Makefile
    patch --batch -p1 < "$project/patches/luci-21.02.patch"
    ./scripts/feeds update -i packages luci
    write_firmware_defaults

    cat >> .config <<DATA

CONFIG_KERNEL_BUILD_USER="$author"
CONFIG_KERNEL_BUILD_DOMAIN="$github"
DATA
    ./scripts/feeds install -a
    make defconfig
    check_selections
    make download -j8
}

collect() {
    cd -- "$work"
    local image manifest digest name
    image="$image_dir/$image_prefix-squashfs-sysupgrade.bin"
    manifest="$image_dir/$image_prefix.manifest"
    [[ -s $image && -s $manifest ]] || fail '缺少 AX6000 sysupgrade 固件或软件包清单'
    tar -xOf "$image" "sysupgrade-$target/CONTROL" | grep -Fxq "BOARD=$target" ||
        fail 'sysupgrade 镜像缺少设备信息'

    mkdir -p bin/Firmware
    digest=$(sha256sum "$image")
    name="AutoBuild-immortalwrt-mt798x-$target-$version-$flag-${digest:0:5}.bin"
    cp -- "$image" "bin/Firmware/$name"
    cp -- sources.buildinfo bin/
    printf '生成固件：%s\n' "$name"
}

publish_release() (
    cd -- "$work/$image_dir"
    local factory="$image_prefix-squashfs-factory.bin"
    local sysupgrade="$image_prefix-squashfs-sysupgrade.bin"
    local initramfs="$image_prefix-initramfs-kernel.bin"
    local image checksum_dir autoupdate_published latest=true
    local run="${GITHUB_RUN_NUMBER:?}.${GITHUB_RUN_ATTEMPT:?}"
    local tag="$version-$flag-$run"
    local downloads="$github/releases/download/$tag"

    for image in "$factory" "$sysupgrade" "$initramfs"; do
        [[ -s $image ]] || fail "缺少发布所需的镜像：$image"
    done
    checksum_dir=$(mktemp -d)
    trap 'rm -f -- "$checksum_dir/sha256sums"; rmdir -- "$checksum_dir"' EXIT
    sha256sum -- "$factory" "$sysupgrade" "$initramfs" > "$checksum_dir/sha256sums"

    # 旧版 LuCI AutoUpdate 优先读取 releases/latest。
    autoupdate_published=$(gh api graphql -f owner="$author" -f name="${repo#*/}" \
        -f query='query($owner: String!, $name: String!) { repository(owner: $owner, name: $name) { release(tagName: "AutoUpdate") { isDraft } } }' \
        --jq '.data.repository.release.isDraft == false')
    if [[ $autoupdate_published == true ]]; then
        latest=false
    fi

    gh release create "$tag" --repo "$repo" --target "${GITHUB_SHA:?}" \
        --title "红米 AX6000 U-Boot 110M $flag · ${date_code:0:4}-${date_code:4:2}-${date_code:6:2}（构建 ${run}）" \
        "--latest=$latest" --notes-file - \
        "$factory#首次安装或恢复（squashfs-factory.bin）" \
        "$sysupgrade#日常升级（squashfs-sysupgrade.bin）" \
        "$initramfs#内存启动（initramfs-kernel.bin）" \
        "$checksum_dir/sha256sums" <<NOTES
适用于红米 AX6000（RB06）的 **U-Boot 110 MiB UBI** 布局。请在刷写前确认当前分区布局并校验下载文件。

1. [首次安装或恢复 · squashfs-factory.bin]($downloads/$factory) — 在已配置 110 MiB 布局的 U-Boot 恢复网页使用。
2. [日常升级 · squashfs-sysupgrade.bin]($downloads/$sysupgrade) — 在相同布局的 OpenWrt 中通过 LuCI 的系统升级页面使用。
3. [临时启动 · initramfs-kernel.bin]($downloads/$initramfs) — 供支持 RAM 启动的引导环境调试或救援。

[SHA-256 校验文件]($downloads/sha256sums) · [Actions 构建记录]($github/actions/runs/${GITHUB_RUN_ID:?}) · [U-Boot 布局说明](https://cmi.hanwckf.top/p/mt798x-uboot-usage/)
NOTES
)

compare_baseline() {
    cd -- "$work/$image_dir"
    diff -u "$project/baseline/version.buildinfo" version.buildinfo
    diff -u <(sed -E 's/(\^[0-9a-f]{7})[0-9a-f]*/\1/' "$project/baseline/feeds.buildinfo") \
        <(sed -E 's/(\^[0-9a-f]{7})[0-9a-f]*/\1/' feeds.buildinfo)
    diff -u <(sort "$project/baseline/packages.manifest") <(sort "$image_prefix.manifest")
    # 新仓库的地址需要写进固件，供 AutoUpdate 查询。
    diff -u <(sed '/^CONFIG_KERNEL_BUILD_DOMAIN=/d' "$project/baseline/config.buildinfo") \
        <(sed '/^CONFIG_KERNEL_BUILD_DOMAIN=/d' config.buildinfo)
    printf '源码版本、feeds、固件包及有效配置与基线一致。\n'
}

validate_inputs
case ${1:-} in
    prepare) prepare ;;
    compile) cd -- "$work"; make -j4 || make -j1 V=s ;;
    collect) collect ;;
    publish-release) publish_release ;;
    compare-baseline) compare_baseline ;;
    *) fail "用法：$0 {prepare|compile|collect|publish-release|compare-baseline}" ;;
esac
