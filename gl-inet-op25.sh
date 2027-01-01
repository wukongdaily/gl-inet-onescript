#!/bin/sh
# GL-iNet MT-3000/MT-6000 OP25固件专用脚本
# by @wukongdaily

HTTP_HOST="https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main"
LIB_COMMON="/tmp/lib-common.sh"
# 标记“已完成一键风格化”的持久文件（/etc 为 overlay，重启保留）；第 5 项据此判断前置条件
STYLE_FLAG="/etc/gl-toolbox-op25.style"

# 设置全局命令 g
cp -f "$0" /usr/bin/g
chmod +x /usr/bin/g

# 下载并加载公共库
load_common_lib() {
    rm -f "$LIB_COMMON"
    wget -O "$LIB_COMMON" "$HTTP_HOST/lib/lib-common.sh" 2>/dev/null || {
        echo "下载公共库失败"
        exit 1
    }
    . "$LIB_COMMON"
}

# 安装argon紫色主题
do_install_argon_apk() {
    echo "正在安装argon紫色主题"
    wget -O /tmp/argon.run "$HTTP_HOST/theme/apk/argon/25-argon.run"
    sh /tmp/argon.run --target /tmp/abc --noexec
    apk add --allow-untrusted /tmp/abc/*.apk
    echo "argon紫色主题安装完成"
}

# 安装 Carbon 主题（上游 github.com/mrjoechen/luci-theme-carbon，Apache-2.0，见 theme/carbon/NOTICE.md）
# 优先官方安装脚本（内嵌签名 apk/ipk 与公钥、自动适配包管理器和依赖），失败回退直装
do_install_carbon() {
    echo "正在安装 Carbon 主题..."
    if wget -O /tmp/carbon-install.sh "$HTTP_HOST/theme/carbon/carbon-install.sh" 2>/dev/null && sh /tmp/carbon-install.sh; then
        green "Carbon 主题安装完成，请退出并重新登录 LuCI 使仪表盘权限生效"
        return 0
    fi
    echo "官方安装脚本未成功，回退为直接安装包..."
    wget -O /tmp/carbon.apk "$HTTP_HOST/theme/carbon/luci-theme-carbon-1.2.6-r1.apk" 2>/dev/null && apk add --allow-untrusted /tmp/carbon.apk
    if [ $? -eq 0 ]; then
        green "Carbon 主题安装完成，请退出并重新登录 LuCI 使仪表盘权限生效"
    else
        red "Carbon 主题安装失败，请检查网络或反馈 issue"
    fi
}

# 安装iStore商店
do_install_istore() {
    echo "正在安装iStore商店"
    wget -O /tmp/istore.run "$HTTP_HOST/theme/25-luci-app-store.run"
    sh /tmp/istore.run
    echo "iStore商店安装完成"
    do_install_needs
}

# 安装 istoreos 风格的首页和网络向导（OP25 走 is-opkg 兼容层，单独菜单触发）
do_install_quickstart_istoreos() {
    if [ ! -f "$STYLE_FLAG" ]; then
        red "请先执行选项 1（一键安装风格化）完成基础环境，再安装 istoreos 风格的首页和网络向导。"
        return 1
    fi
    # OP25 是 apk 包管理器，必须走 is-opkg 兼容层，不能下载/安装 opkg 的 .ipk
    is-opkg install luci-i18n-quickstart-zh-cn
    wget -O /etc/config/quickstart "$HTTP_HOST/config/quickstart"
    do_install_new_quickstart
}

# 设置默认风扇开始工作的温度
do_setup_default_temp() {
    echo "正在设置默认风扇开始工作的温度"
    temp=50
    uci set glfan.@globals[0].temperature="$temp"
    uci set glfan.@globals[0].warn_temperature="$temp"
    uci set glfan.@globals[0].integration=4
    uci set glfan.@globals[0].differential=20
    uci commit glfan
    /etc/init.d/gl_fan restart
}

# 安装个性化辅助UI
do_install_ui_helper_apk() {
    echo "正在安装UI助手APK"
    wget -O /tmp/uihelper.apk "$HTTP_HOST/theme/apk/uihelper/uihelper.apk"
    apk add --allow-untrusted /tmp/uihelper.apk
    echo "UI助手APK安装完成"
}

do_install_needs() {
    is-opkg install luci-i18n-ttyd-zh-cn
    is-opkg install app-meta-sftp
}

# ============================================================================
# APK --allow-untrusted 开关（针对 OP25 的 apk 包管理器）
# 改 /usr/libexec/package-manager-call 里的 action="add" ↔ action="add --allow-untrusted"
# ============================================================================
APK_PM_CALL="/usr/libexec/package-manager-call"

apk_untrusted_state() {
    if [ -f "$APK_PM_CALL" ] && grep -q 'action="add --allow-untrusted"' "$APK_PM_CALL" 2>/dev/null; then
        echo "on"
    else
        echo "off"
    fi
}

apk_untrusted_enable() {
    if [ ! -f "$APK_PM_CALL" ]; then
        red "未找到 $APK_PM_CALL，跳过 --allow-untrusted 设置"
        return 1
    fi
    sed -i 's/^[[:space:]]*action="add"$/                action="add --allow-untrusted"/' "$APK_PM_CALL"
    green "已开启：apk add 默认追加 --allow-untrusted"
}

apk_untrusted_disable() {
    if [ ! -f "$APK_PM_CALL" ]; then
        red "未找到 $APK_PM_CALL，跳过"
        return 1
    fi
    sed -i 's/^[[:space:]]*action="add --allow-untrusted"$/                action="add"/' "$APK_PM_CALL"
    green "已关闭：恢复为 apk add"
}

apk_untrusted_toggle() {
    if [ "$(apk_untrusted_state)" = "on" ]; then
        apk_untrusted_disable
    else
        apk_untrusted_enable
    fi
}

# ============================================================================
# 一键执行函数
# ============================================================================
run_quick_install() {
    green "正在安装 LuCI 管理界面..."
    sh /usr/bin/init_luci.sh web > /dev/null 2>&1
    green "LuCI 安装完成"
    apk_untrusted_enable
    if ! command -v tty > /dev/null 2>&1; then
        cat > /usr/bin/tty << 'EOF'
#!/bin/sh
echo "/dev/pts/0"
EOF
        chmod +x /usr/bin/tty
    fi
    do_setup_default_temp
    do_install_argon_apk
    do_install_istore
    add_author_info
    do_install_ui_helper_apk
    do_install_run
    : > "$STYLE_FLAG"
    echo "安装完毕！"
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
    au_state=$(apk_untrusted_state)
    [ "$au_state" = "on" ] && au_txt="已开启" || au_txt="已关闭"
    echo "***********************************************************************"
    echo "*      一键安装工具箱(for gl-inet Router)"
    echo "*      OP25固件专用 by @wukongdaily"
    echo "**********************************************************************"
    echo "*      当前的路由器型号: $gl_name"
    echo
    green "*******GL-iNet MT-3000 op25"
    green "*******GL-iNet MT-6000 op25"
    green "*******GL-iNet MT-3600BE op25"
    green "*******GL-iNet MT-5000 op25"
    green "*******GL-iNet VB7200BE op25"
    echo
    light_magenta " 1. 一键安装风格化"
    echo
    echo " 2. 安装软件安装器(支持run/zip/tar.gz/ipk/apk)"
    echo " 3. 安装Carbon主题"
    echo " 4. 安装Argon紫色主题"
    echo " 5. 安装iStore商店"
    echo " 6. 安装个性化辅助UI"
    echo " 7. 安装istoreos风格的首页和网络向导"
    echo " 8. APK --allow-untrusted 开关 (当前: $au_txt)"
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
            do_install_carbon
        ;;
        4)
            do_install_argon_apk
        ;;
        5)
            do_install_istore
        ;;
        6)
            do_install_ui_helper_apk
        ;;
        7)
            do_install_quickstart_istoreos
        ;;
        8)
            apk_untrusted_toggle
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