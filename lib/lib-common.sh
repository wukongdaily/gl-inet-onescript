#!/bin/sh
# GL-iNet 路由器工具箱公共函数库
# by @wukongdaily

# ============================================================================
# 颜色输出函数
# ============================================================================
red() { printf "\033[31m\033[01m%s\033[0m\n" "$1"; }
green() { printf "\033[32m\033[01m%s\033[0m\n" "$1"; }
yellow() { printf "\033[33m\033[01m%s\033[0m\n" "$1"; }
blue() { printf "\033[34m\033[01m%s\033[0m\n" "$1"; }
light_magenta() { printf "\033[95m\033[01m%s\033[0m\n" "$1"; }
light_yellow() { printf "\033[93m\033[01m%s\033[0m\n" "$1"; }
cyan() { printf "\033[38;2;0;255;255m%s\033[0m\n" "$1"; }

# ============================================================================
# 全局变量
# ============================================================================
HTTP_HOST="https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main"
third_party_source="https://istore.linkease.com/repo/all/nas_luci"

# ============================================================================
# 路由器信息获取
# ============================================================================
get_router_name() {
    model_info=""
    if [ -f /proc/gl-hw-info/model ]; then
        model_info=$(cat /proc/gl-hw-info/model)
    fi
    if [ -f /tmp/sysinfo/model ]; then
        model_info="$model_info $(cat /tmp/sysinfo/model)"
    fi
    echo "$model_info"
}

get_router_hostname() {
    hostname=$(uci get system.@system[0].hostname)
    echo "$hostname 路由器"
}

# ============================================================================
# 机型白名单（GL.iNet）—— 各脚本启动时经 check_model_supported 校验
# 维护新机型：在 SUPPORTED_MODELS 追加去横杠的小写标识（可只写前缀，
# 如 mt3600 同时覆盖 mt3600be）。main.sh 不加载本库，名单在 main.sh 内有同步副本。
# ============================================================================
SUPPORTED_MODELS="mt2500a mt3000 mt6000 mt3600 mt5000 be3600 be6500 be9300 be14000 e5800 mudi7 vb7200be"
SUPPORTED_MODELS_DESC="MT2500A / MT3000 / MT6000 / MT3600(BE) / MT5000 / BE3600 / BE6500 / BE9300 / BE14000 / Mudi7(E5800) / VB7200BE"

check_model_supported() {
    local raw model
    raw=$(get_router_name)
    model=$(printf '%s' "$raw" | awk '{print $1}' | tr -cd 'A-Za-z0-9' | tr 'A-Z' 'a-z')
    for m in $SUPPORTED_MODELS; do
        case "$model" in
            *"$m"*) return 0 ;;
        esac
    done
    red "抱歉，暂不支持该机型: ${raw:-未知}"
    echo "本工具箱仅支持 GL.iNet 以下机型：$SUPPORTED_MODELS_DESC"
    return 1
}

# ============================================================================
# 系统判断
# ============================================================================
is_iStoreOS() {
    DISTRIB_ID=$(cat /etc/openwrt_release | grep "DISTRIB_ID" | cut -d "'" -f 2)
    if [ "$DISTRIB_ID" = "iStoreOS" ]; then
        return 0
    else
        return 1
    fi
}

# ============================================================================
# OPKG 签名管理
# ============================================================================
remove_check_signature_option() {
    local opkg_conf="/etc/opkg.conf"
    sed -i '/option check_signature/d' "$opkg_conf"
}

add_check_signature_option() {
    local opkg_conf="/etc/opkg.conf"
    echo "option check_signature 1" >>"$opkg_conf"
}

# ============================================================================
# 软件源设置
# ============================================================================
setup_software_source() {
    if [ "$1" -eq 0 ]; then
        echo "# add your custom package feeds here" >/etc/opkg/customfeeds.conf
        if is_iStoreOS; then
            add_check_signature_option
        fi
        opkg update
        elif [ "$1" -eq 1 ]; then
        remove_check_signature_option
        echo "# add your custom package feeds here" >/etc/opkg/customfeeds.conf
        echo "src/gz third_party_source $third_party_source" >>/etc/opkg/customfeeds.conf
        opkg update
    else
        echo "Invalid option. Please provide 0 or 1."
    fi
}

# ============================================================================
# DHCP 域名映射 (解决安卓原生TV首次连不上wifi的问题)
# ============================================================================
add_dhcp_domain() {
    local domain_name="time.android.com"
    local domain_ip="203.107.6.88"
    
    existing_records=$(uci show dhcp | grep "dhcp.@domain\[[0-9]\+\].name='$domain_name'")
    if [ -z "$existing_records" ]; then
        uci add dhcp domain
        uci set "dhcp.@domain[-1].name=$domain_name"
        uci set "dhcp.@domain[-1].ip=$domain_ip"
        uci commit dhcp
    fi
}

# ============================================================================
# 作者信息添加
# ============================================================================
add_author_info() {
    uci set system.@system[0].description='wukongdaily'
    uci set system.@system[0].notes='文档说明:
    https://wukongdaily.github.io/'
    uci commit system
    
    sed -i "s/boardinfo.kernel,_('Local Time')/boardinfo.kernel,'脚本美化','wukongdaily',_('Local Time')/" /www/luci-static/resources/view/status/include/10_system.js
    rm -rf /tmp/luci-*
    /etc/init.d/uhttpd restart
}

# ============================================================================
# 基础初始化
# ============================================================================
setup_base_init() {
    add_author_info
    add_dhcp_domain
    uci set system.@system[0].zonename='Asia/Shanghai'
    uci set system.@system[0].timezone='CST-8'
    uci commit system
    /etc/init.d/system reload
}

show_completion_message() {
    green "安装完毕！"
    green "作者更多动态务必收藏：https://wukongdaily.github.io/"
}

# ============================================================================
# 隐藏首页无用元素
# ============================================================================
hide_ui_elements() {
    TARGET="/www/luci-static/quickstart/style.css"
    MARKER="/* hide custom luci elements */"
    
    if ! grep -q "$MARKER" "$TARGET"; then
        cat <<EOF >>"$TARGET"

$MARKER
/* 隐藏首页格式化按钮 */
.value-data button {
  display: none !important;
}

/* 隐藏网络页的第 3 个 item */
#main > div > div.network-container.align-c > div > div > div:nth-child(3) {
  display: none !important;
}

/* 隐藏网络页的第 5 个 item */
#main > div > div.network-container.align-c > div > div > div:nth-child(5) {
  display: none !important;
}

/* 隐藏 feature-card.pink */
#main > div > div.card-container > div.feature-card.pink {
  display: none !important;
}

EOF
        echo "✅ 自定义元素已隐藏"
    else
        echo "⚠️ 无需重复操作"
    fi
}

# ============================================================================
# 文件传输插件安装
# ============================================================================
do_install_filetransfer() {
    mkdir -p /tmp/luci-app-filetransfer/
    cd /tmp/luci-app-filetransfer/
    wget --user-agent="Mozilla/5.0" -O luci-app-filetransfer_all.ipk "$HTTP_HOST/luci-app-filetransfer/luci-app-filetransfer_all.ipk"
    wget --user-agent="Mozilla/5.0" -O luci-lib-fs_1.0-14_all.ipk "$HTTP_HOST/luci-app-filetransfer/luci-lib-fs_1.0-14_all.ipk"
    opkg install *.ipk --force-depends
}

# ============================================================================
# Argon 主题依赖安装
# ============================================================================
do_install_depends_ipk() {
    wget --user-agent="Mozilla/5.0" -O "/tmp/luci-lua-runtime_all.ipk" "$HTTP_HOST/theme/luci-lua-runtime_all.ipk"
    wget --user-agent="Mozilla/5.0" -O "/tmp/libopenssl3.ipk" "$HTTP_HOST/theme/libopenssl3.ipk"
    opkg install "/tmp/luci-lua-runtime_all.ipk"
    opkg install "/tmp/libopenssl3.ipk"
}

# ============================================================================
# Argon 主题安装
# ============================================================================
do_install_argon_skin() {
    echo "正在尝试安装argon主题..."
    do_install_depends_ipk
    opkg update
    opkg install luci-lib-ipkg
    wget --user-agent="Mozilla/5.0" -O "/tmp/luci-theme-argon.ipk" "$HTTP_HOST/theme/luci-theme-argon-master_2.2.9.4_all.ipk"
    wget --user-agent="Mozilla/5.0" -O "/tmp/luci-app-argon-config.ipk" "$HTTP_HOST/theme/luci-app-argon-config_0.9_all.ipk"
    wget --user-agent="Mozilla/5.0" -O "/tmp/luci-i18n-argon-config-zh-cn.ipk" "$HTTP_HOST/theme/luci-i18n-argon-config-zh-cn.ipk"
    cd /tmp/
    opkg install luci-theme-argon.ipk luci-app-argon-config.ipk luci-i18n-argon-config-zh-cn.ipk
    if [ $? -eq 0 ]; then
        echo "argon主题 安装成功"
        uci set luci.main.mediaurlbase='/luci-static/argon'
        uci set luci.main.lang='zh_cn'
        uci commit
        sed -i 's/value="<%:Login%>"/value="登录"/' /usr/lib/lua/luci/view/themes/argon/sysauth.htm
        echo "重新登录web页面后, 查看新主题"
    else
        echo "argon主题 安装失败! 建议再执行一次!"
    fi
}

# ============================================================================
# 高级卸载插件安装
# ============================================================================
install_advanced_uninstall() {
    gl_name=$(get_router_name)
    if echo "$gl_name" | grep -qi "mt6000"; then
        return 0
    fi
    if command -v apk > /dev/null 2>&1; then
        echo "高级卸载插件暂不支持 APK 包管理器的 OpenWrt 系统"
        echo "请在 OPKG 包管理器的系统上使用此功能"
        return 1
    fi
    if ! command -v is-opkg > /dev/null 2>&1; then
        echo "请先安装 iStore 商店后再安装高级卸载插件"
        echo "执行一键安装风格化即可自动安装 iStore 商店"
        return 1
    fi
    echo "正在安装高级卸载插件..."
    wget --user-agent="Mozilla/5.0" -O "/tmp/luci-app-uninstall.run" "https://plugin.vumstar.com/download/luci-app-uninstall.run"
    sh /tmp/luci-app-uninstall.run
    echo "高级卸载插件安装完成"
}

# ============================================================================
# iStore 商店安装 (64位)
# ============================================================================
do_istore() {
    echo "do_istore 64bit ==================>"
    opkg update
    URL="https://istore.istoreos.com/repo/all/store/"
    DIR="/tmp/ipk_store"
    mkdir -p "$DIR"
    cd "$DIR" || exit 1
    
    for ipk in $(wget -qO- "$URL" | grep -oE 'href="[^"]+\.ipk"' | cut -d'"' -f2); do
        echo "下载 $ipk"
        wget -q "${URL}${ipk}"
    done
    
    opkg install ./*.ipk
}

# ============================================================================
# iStore 商店安装 (通用方法)
# ============================================================================
do_istore_generic() {
    echo "do_istore method==================>"
    ISTORE_REPO=https://istore.linkease.com/repo/all/store
    FCURL="curl --fail --show-error"
    
    curl -V >/dev/null 2>&1 || {
        echo "prereq: install curl"
        opkg info curl | grep -Fqm1 curl || opkg update
        opkg install curl
    }
    
    IPK=$($FCURL "$ISTORE_REPO/Packages.gz" | zcat | grep -m1 '^Filename: luci-app-store.*\.ipk$' | sed -n -e 's/^Filename: \(.\+\)$/\1/p')
    
    [ -n "$IPK" ] || exit 1
    
    $FCURL "$ISTORE_REPO/$IPK" | tar -xzO ./data.tar.gz | tar -xzO ./bin/is-opkg >/tmp/is-opkg
    
    [ -s "/tmp/is-opkg" ] || exit 1
    
    chmod 755 /tmp/is-opkg
    /tmp/is-opkg update
    /tmp/is-opkg opkg install --force-reinstall luci-lib-taskd luci-lib-xterm
    /tmp/is-opkg opkg install --force-reinstall luci-app-store || exit $?
    [ -s "/etc/init.d/tasks" ] || /tmp/is-opkg opkg install --force-reinstall taskd
    [ -s "/usr/lib/lua/luci/cbi.lua" ] || /tmp/is-opkg opkg install luci-compat >/dev/null 2>&1
}

# ============================================================================
# Quickstart 下载
# ============================================================================
download_luci_quickstart() {
    REPO_URL="https://repo.istoreos.com/repo/all/nas_luci/"
    DOWNLOAD_DIR="/tmp/ipk_downloads"
    mkdir -p "$DOWNLOAD_DIR"
    
    wget -qO- "$REPO_URL" | grep -oE 'href="[^"]*quickstart[^"]*\.ipk"' |
    sed 's/href="//;s/"//' | while read -r FILE; do
        echo "📦 正在下载: $FILE"
        wget -q -P "$DOWNLOAD_DIR" "$REPO_URL$FILE"
    done
    
    echo "✅ 所有 quickstart 相关 IPK 文件已下载到: $DOWNLOAD_DIR"
}

download_lib_quickstart() {
    REPO_URL="https://repo.istoreos.com/repo/aarch64_cortex-a53/nas/"
    DOWNLOAD_DIR="/tmp/ipk_downloads"
    mkdir -p "$DOWNLOAD_DIR"
    
    wget -qO- "$REPO_URL" | grep -oE 'href="[^"]*quickstart[^"]*\.ipk"' |
    sed 's/href="//;s/"//' | while read -r FILE; do
        echo "📦 正在下载: $FILE"
        wget -q -P "$DOWNLOAD_DIR" "$REPO_URL$FILE"
    done
    
    echo "✅ 所有 quickstart 相关 IPK 文件已下载到: $DOWNLOAD_DIR"
}

# ============================================================================
# 新首页风格安装 目前仓库内已经是最新quickstart了，无需更新安装
# ============================================================================
do_install_new_quickstart() {
    hide_ui_elements
    green "首页风格安装完毕！"
    green "作者更多动态务必收藏：https://wukongdaily.github.io/"
}

# ============================================================================
# UI 辅助插件安装
# ============================================================================
do_install_ui_helper() {
    local ipk_file="/tmp/glinjector_3.0.6-7_all.ipk"
    local sha_file="${ipk_file}.sha256"
    
    echo "📥 正在下载 UI辅助插件..."
    wget -O "$sha_file" "$HTTP_HOST/ui/glinjector_3.0.6-7_all.ipk.sha256" || {
        echo "❌ 下载 SHA256 文件失败"
        return 1
    }
    
    wget --user-agent="Mozilla/5.0" -O "$ipk_file" "$HTTP_HOST/ui/glinjector_3.0.6-7_all.ipk" || {
        echo "❌ 下载 IPK 文件失败"
        return 1
    }
    
    echo "🔐 正在进行 SHA256 校验..."
    
    cd "$(dirname "$ipk_file")"
    sha256sum -c "$sha_file" || {
        echo "❌ 校验失败：文件已损坏或未完整下载"
        rm -f "$ipk_file"
        return 1
    }
    
    echo "✅ 校验通过，开始安装..."
    
    opkg update
    opkg install "$ipk_file"
}

# ============================================================================
# 恢复出厂设置
# ============================================================================
recovery() {
    echo "⚠️ 警告：此操作将恢复出厂设置，所有配置将被清除！"
    echo "⚠️ 请确保已备份必要数据。"
    read -p "是否确定执行恢复出厂设置？(yes/[no]): " confirm
    
    if [ "$confirm" = "yes" ]; then
        echo "正在执行恢复出厂设置..."
        firstboot -y >/dev/null 2>&1
        echo "操作完成，正在重启设备..."
        reboot
    else
        echo "操作已取消。"
    fi
}

# ============================================================================
# 风扇温度设置
# ============================================================================
set_glfan_temp() {
    echo "兼容带风扇机型的GL-iNet路由器"
    echo "请输入风扇开始工作的温度(建议40-70之间的整数):"
    read temp
    
    if [[ $temp =~ ^[0-9]+$ ]]; then
        uci set glfan.@globals[0].temperature="$temp"
        uci set glfan.@globals[0].warn_temperature="$temp"
        uci set glfan.@globals[0].integration=4
        uci set glfan.@globals[0].differential=20
        uci commit glfan
        /etc/init.d/gl_fan restart
        echo "设置成功！稍等片刻,请查看风扇转动情况"
    else
        echo "错误: 请输入整数."
    fi
}

# ============================================================================
# 软件安装器 luci-app-run（LuCI 内上传并执行 run/zip/tar.gz/ipk/apk）
# 包由 @wukongdaily 自建，托管在仓库 run/ 目录；文件名不含版本号，
# 插件自带在线更新，升级时直接覆盖 run/ 下的同名包与 .sha256 即可，无需改脚本
# ============================================================================
RUN_APK_NAME="luci-app-run.apk"
RUN_IPK_NAME="luci-app-run.ipk"

# 判定包管理器：与 main.sh 的分流口径保持一致（command -v apk），
# 另以 apk 包数据库兜底，确保 apk 设备永远只装 .apk、不碰 opkg
run_pkg_manager() {
    if command -v apk >/dev/null 2>&1 || [ -f /lib/apk/db/installed ]; then
        echo "apk"
    else
        echo "opkg"
    fi
}

run_reload_services() {
    [ -x /etc/init.d/rpcd ] && /etc/init.d/rpcd restart >/dev/null 2>&1
    [ -x /etc/init.d/uhttpd ] && /etc/init.d/uhttpd restart >/dev/null 2>&1
}

# 下载 -> 校验 -> 安装；$1=包文件名 $2..=安装命令（包路径自动追加在末尾）
run_install_pkg() {
    local name="$1"
    local file="/tmp/$1"
    shift
    echo "📥 正在下载 $name ..."
    wget --user-agent="Mozilla/5.0" -O "$file" "$HTTP_HOST/run/$name" || {
        echo "❌ 下载失败，请检查网络后重试"
        return 1
    }
    if wget -O "${file}.sha256" "$HTTP_HOST/run/$name.sha256" 2>/dev/null; then
        echo "🔐 正在进行 SHA256 校验..."
        (cd /tmp && sha256sum -c "${name}.sha256") || {
            echo "❌ 校验失败：文件已损坏或未完整下载"
            rm -f "$file"
            return 1
        }
    fi
    echo "🔧 正在安装 $name ..."
    "$@" "$file"
}

do_install_run() {
    local pm name cmd
    pm=$(run_pkg_manager)
    if [ "$pm" = "apk" ]; then
        # apk 设备只装 apk 包：混用 opkg / .ipk 会污染包数据库，失败也不跨格式回退
        name="$RUN_APK_NAME"
        cmd="apk add --allow-untrusted"
    else
        name="$RUN_IPK_NAME"
        cmd="opkg install"
    fi
    if ! run_install_pkg "$name" $cmd; then
        red "软件安装器安装失败（$pm 方式），请检查网络或反馈 issue"
        return 1
    fi
    run_reload_services
    green "软件安装器安装完成，重新登录 LuCI 后在 系统 → 软件安装器 使用"
    # 解压发生在设备端：精简固件可能 unzip / bsdtar / busybox unzip 三个都没有
    if ! command -v unzip >/dev/null 2>&1 && ! command -v bsdtar >/dev/null 2>&1 &&
        ! (command -v busybox >/dev/null 2>&1 && busybox unzip -v >/dev/null 2>&1); then
        yellow "提示：本机缺少 zip 解压工具，上传 .zip 会失败（.run/.sh/.ipk/.apk/.tar.gz 不受影响）"
        if [ "$pm" = "apk" ]; then
            yellow "      需要处理 .zip 时执行：apk add unzip"
        else
            yellow "      需要处理 .zip 时执行：opkg update && opkg install unzip"
        fi
    fi
    return 0
}

