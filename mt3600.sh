#!/bin/sh
# GL-iNet MT3600 一键工具箱
# by @wukongdaily

HTTP_HOST="https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main"
LIB_COMMON="/tmp/lib-common.sh"
# 标记“已完成一键风格化”的持久文件（/etc 为 overlay，重启保留）；quickstart 菜单项据此判断前置条件
STYLE_FLAG="/etc/gl-toolbox.style"

# 下载并加载公共库
load_common_lib() {
    rm -f "$LIB_COMMON"
    wget -O "$LIB_COMMON" "$HTTP_HOST/lib/lib-common.sh" 2>/dev/null || {
        echo "下载公共库失败"
        exit 1
    }
    . "$LIB_COMMON"
}

# MT3600 专用：架构配置
add_arch() {
    if ! wget -O /etc/opkg/arch.conf $HTTP_HOST/mtarch/arch.conf; then
        echo "下载 arch.conf 失败，脚本终止。"
        exit 1
    fi
}

# 安装应用商店和主题
install_istore_os_style() {
    do_install_argon_skin
    opkg install luci-i18n-ttyd-zh-cn
    opkg install openssh-sftp-server
    do_install_filetransfer
    FILE_PATH="/etc/openwrt_release"
    NEW_DESCRIPTION="Openwrt like iStoreOS Style by wukongdaily"
    CONTENT=$(cat $FILE_PATH)
    UPDATED_CONTENT=$(echo "$CONTENT" | sed "s/DISTRIB_DESCRIPTION='[^']*'/DISTRIB_DESCRIPTION='$NEW_DESCRIPTION'/")
    echo "$UPDATED_CONTENT" >$FILE_PATH
}

# 首页和网络向导
do_quickstart() {
    if [ ! -f "$STYLE_FLAG" ]; then
        red "请先执行选项 1（一键iStoreOS风格化）完成基础环境，再安装 istoreos 风格的首页和网络向导。"
        return 1
    fi
    download_lib_quickstart
    download_luci_quickstart
    opkg install /tmp/ipk_downloads/*.ipk
    do_install_new_quickstart
    do_install_ui_helper_silent
}

# 自动安装UI辅助插件
do_install_ui_helper_silent() {
    local ipk_file="/tmp/glinjector_3.0.5-6_all.ipk"
    local sha_file="${ipk_file}.sha256"
    
    wget -O "$sha_file" "$HTTP_HOST/ui/glinjector_3.0.5-6_all.ipk.sha256" || return 1
    wget --user-agent="Mozilla/5.0" -O "$ipk_file" "$HTTP_HOST/ui/glinjector_3.0.5-6_all.ipk" || return 1
    
    cd "$(dirname "$ipk_file")"
    sha256sum -c "$sha_file" || {
        rm -f "$ipk_file"
        return 1
    }
    
    opkg update
    opkg install "$ipk_file"
}

# ============================================================================
# 一键执行函数
# ============================================================================
run_quick_install() {
    sh /usr/bin/init_luci.sh web
    add_arch
    install_istore_os_style
    setup_base_init
    do_istore
    : > "$STYLE_FLAG"
    do_install_run
    show_completion_message
}

# ============================================================================
# 主程序
# ============================================================================
load_common_lib

# 仅支持 GL.iNet 指定机型（白名单见 lib-common.sh）
if ! check_model_supported; then
    exit 1
fi

# 检查是否传入 --quick 参数
if [ "$1" = "--quick" ] || [ "$1" = "-q" ]; then
    run_quick_install
    exit 0
fi

while true; do
    clear
    gl_name=$(get_router_name)
    result="GL-iNet MT3600BE 一键iStoreOS风格化"
    echo "***********************************************************************"
    echo "*      一键安装工具箱(for gl-inet MT3600BE)  by @wukongdaily"
    echo "**********************************************************************"
    echo "*******支持的机型列表***************************************************"
    green "*******GL-iNet MT3600BE********"
    echo
    
    light_magenta " 1. $result"
    echo
    light_magenta " 2. 安装软件安装器(支持run/zip/tar.gz/ipk/apk)"
    echo
    light_magenta " 3. 安装argon紫色主题"
    echo
    light_magenta " 4. 单独安装iStore商店"
    echo
    light_magenta " 5. 隐藏首页格式化按钮"
    echo
    light_magenta " 6. 设置风扇工作温度"
    echo
    light_magenta " 7. 安装个性化UI辅助插件(by VMatrices)"
    echo
    light_magenta " 8. 恢复出厂设置/重置路由器"
    echo
    light_magenta " 9. 安装istoreos风格的首页和网络向导"
    echo
    echo " Q. 退出本程序"
    echo
    read -p "请选择一个选项: " choice
    
    case $choice in
        1)
            run_quick_install
        ;;
        2)
            do_install_run
        ;;
        3)
            do_install_argon_skin
        ;;
        4)
            do_istore
        ;;
        5)
            hide_ui_elements
        ;;
        6)
            set_glfan_temp
        ;;
        7)
            do_install_ui_helper
        ;;
        8)
            recovery
        ;;
        9)
            do_quickstart
        ;;
        q | Q)
            echo "退出"
            exit 0
        ;;
        *)
            echo "无效选项，请重新选择。"
        ;;
    esac
    
    read -p "按 Enter 键继续..."
done