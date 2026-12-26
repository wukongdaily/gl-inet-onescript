#!/bin/sh
# GL-iNet 路由器一键安装工具箱 - 主脚本
# by @wukongdaily

# 定义颜色输出函数
red() { printf "\033[31m\033[01m%s\033[0m\n" "$1"; }
green() { printf "\033[32m\033[01m%s\033[0m\n" "$1"; }
yellow() { printf "\033[33m\033[01m%s\033[0m\n" "$1"; }
blue() { printf "\033[34m\033[01m%s\033[0m\n" "$1"; }
light_magenta() { printf "\033[95m\033[01m%s\033[0m\n" "$1"; }
light_yellow() { printf "\033[93m\033[01m%s\033[0m\n" "$1"; }
cyan() { printf "\033[38;2;0;255;255m%s\033[0m\n" "$1"; }

HTTP_HOST="https://cafe.cpolar.cn/wkdaily/gl/raw/branch/main"
SCRIPT_DIR="/tmp/gl-scripts"

## 安装标识：仅用于匿名统计使用设备数。文件内容：第 1 行 ID，第 2 行省份代码（可空）
## ID = 网卡MAC+时间戳的 md5 摘要，不含机型/IP/任何个人信息
## 省份 = ip-api.com 返回的 ISO 3166-2 粗粒度区域代码（CN-GD → GD），仅首次成功获取后缓存
get_install_id() {
    for f in /etc/gl-toolbox.uid /tmp/gl-toolbox.uid; do
        if [ -s "$f" ]; then
            head -n1 "$f"
            return
        fi
    done
    raw="$(head -n1 /sys/class/net/br-lan/address 2>/dev/null)$(head -n1 /sys/class/net/eth0/address 2>/dev/null)$(date +%s)$$"
    new_id=$(printf '%s' "$raw" | md5sum 2>/dev/null | cut -c1-16)
    [ -z "$new_id" ] && new_id="no$(awk "BEGIN{srand();print int(rand()*999999)}" 2>/dev/null)$RANDOM"
    for f in /etc/gl-toolbox.uid /tmp/gl-toolbox.uid; do
        if ! ( umask 077; printf '%s\n\n' "$new_id" > "$f" ) 2>/dev/null; then
            :
        else
            break
        fi
    done
    echo "$new_id"
}
INSTALL_ID=$(get_install_id)
export INSTALL_ID

## 省份代码：从 uid 文件第 2 行读取；若不存在且首次运行则查一次（3s 超时，失败静默，不重试）
get_province() {
    for f in /etc/gl-toolbox.uid /tmp/gl-toolbox.uid; do
        if [ -s "$f" ]; then
            sed -n '2p' "$f" 2>/dev/null
            return
        fi
    done
    echo ""
}
fetch_province_once() {
    # 已经有值就不再请求
    [ -n "$(get_province)" ] && return
    # 只有能访问 ip-api 才尝试；失败/超时/无响应 → 写入空行占位，之后不再重试
    resp=$(wget -q -T 3 -t 1 -O - "http://ip-api.com/json/?fields=status,region" 2>/dev/null)
    code=$(echo "$resp" | sed -n 's/.*"region":"\([A-Z]\{2,3\}\)".*/\1/p')
    for f in /etc/gl-toolbox.uid /tmp/gl-toolbox.uid; do
        if [ -f "$f" ]; then
            printf '%s\n%s\n' "$INSTALL_ID" "$code" > "$f" 2>/dev/null && break
        fi
    done
}
# 同步获取省份：仅在缓存为空时触发一次，wget -T 3 已封顶 ~3s，命中缓存后秒回。
# 原为后台异步 `fetch_province_once &`，但紧接着就同步读缓存，后台那次网络查询来不及写完，
# 导致 PROVINCE 恒为空、上报永远不带 &r=（省份统计全缺）。改为同步后首报即可带上省份。
fetch_province_once
PROVINCE=$(get_province)

## 地区线索：只读路由器自身的时区设置，不联网、不含 IP、不含任何个人信息
## 拿不到就留空，留空则不追加该参数
get_tz_hint() {
    tz=""
    if [ -f /etc/systemtime/zone ]; then
        tz=$(head -n1 /etc/systemtime/zone 2>/dev/null)
    fi
    if [ -z "$tz" ] && [ -f /etc/config/system ]; then
        tz=$(grep -oE "option[[:space:]]+zonename[[:space:]]+'[^']+'" /etc/config/system 2>/dev/null | head -n1 | sed "s/.*'\(.*\)'/\1/")
    fi
    if [ -z "$tz" ] && [ -f /etc/timezone ]; then
        tz=$(head -n1 /etc/timezone 2>/dev/null)
    fi
    if [ -z "$tz" ]; then
        tz=$(date +%Z 2>/dev/null)
    fi
    printf '%s' "$tz" | tr -cd 'A-Za-z0-9/_+-' | cut -c1-32
}
TZ_HINT=$(get_tz_hint)

##获取软路由型号信息
# 同时读取 GL-iNet 原厂硬件信息和 OpenWrt 系统信息，确保机型识别准确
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

## 下载并运行脚本
download_and_run_script() {
    local script_name="$1"
    mkdir -p "$SCRIPT_DIR"
    local script_path="$SCRIPT_DIR/$script_name"
    
    green "正在下载 $script_name..."
    local trace="u=$INSTALL_ID"
    [ -n "$TZ_HINT" ] && trace="$trace&z=$TZ_HINT"
    [ -n "$PROVINCE" ] && trace="$trace&r=$PROVINCE"
    # 机型标识：取 get_router_name 首个字段（/proc/gl-hw-info/model），
    # 让服务端按真实机型统计，而不是按被拉取的脚本名（op25 等通用脚本会被多机型共用）
    local model_id
    model_id=$(get_router_name | awk '{print $1}' | tr -cd 'A-Za-z0-9._-' | cut -c1-32)
    [ -n "$model_id" ] && trace="$trace&m=$model_id"
    wget -O "$script_path" "$HTTP_HOST/$script_name?$trace" 2>/dev/null || {
        red "下载 $script_name 失败"
        return 1
    }
    chmod +x "$script_path"
    green "正在启动 $script_name..."
    sh "$script_path"
}

## 自动检测路由器型号并调用对应脚本
auto_detect_and_run() {
    gl_name=$(get_router_name)
    echo "检测到路由器型号: $gl_name"
    
    case "$gl_name" in
        *BE6500* | *be6500*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be6500.sh"
            fi
        ;;
        *BE9300* | *be9300*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be9300.sh"
            fi
        ;;
        *BE3600* | *be3600*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be3600.sh"
            fi
        ;;
        *BE14000* | *be14000*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "gl-inet-op24.sh"
            fi
        ;;
        *MT5000* | *mt5000*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mt5000.sh"
            fi
        ;;
        *MT3600* | *mt3600* | *mt3600be* | *MT3600BE*)
            if echo "$gl_name" | grep -qi "mt3600be" && grep -q "25\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mt3600.sh"
            fi
        ;;
        *E5800* | *e5800* | *Mudi* | *mudi*)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mudi7.sh"
            fi
        ;;
        *MT-3000* | *mt3000* | *MT3000*)
            if grep -q "25\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op25.sh"
                elif grep -q "24\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op24.sh"
            else
                download_and_run_script "gl-inet.sh"
            fi
        ;;
        *MT-6000* | *mt6000* | *MT6000*)
            if grep -q "25\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op25.sh"
                elif grep -q "24\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op24.sh"
            else
                download_and_run_script "gl-inet.sh"
            fi
        ;;
        *MT-2500* | *mt2500* | *MT2500*)
            download_and_run_script "gl-inet.sh"
        ;;
        *VB7200BE* | *vb7200be* | *VB7200* | *vb7200*)
            download_and_run_script "gl-inet-op25.sh"
        ;;
        *)
            red "抱歉，暂不支持该机型: $gl_name"
            echo "您可以手动选择机型运行对应脚本"
            return 1
        ;;
    esac
}

## 手动选择机型
select_model() {
    echo
    echo "请选择您的路由器型号:"
    echo
    green " 1. GL-iNet BE-6500"
    green " 2. GL-iNet BE-9300"
    green " 3. GL-iNet BE-3600"
    green " 4. GL-iNet MT-5000"
    green " 5. GL-iNet MT-3600"
    green " 6. GL-iNet Mudi 7 (GL-E5800)"
    echo
    green " 7. GL-iNet MT-2500A"
    green " 8. GL-iNet MT-3000"
    green " 9. GL-iNet MT-6000"
    echo
    green "10. GL-iNet MT-3000 (OP24固件)"
    green "11. GL-iNet MT-6000 (OP24固件)"
    green "12. GL-iNet MT-3000/MT-6000 (OP25固件)"
    echo
    green "13. MT-3000 换分区助手 (U盘扩容)"
    green "14. GL-iNet MT-3600BE (OP25固件)"
    green "15. GL-iNet VB7200BE (OP25固件)"
    echo
    green "16. GL-iNet BE-14000"
    echo
    echo " Q. 退出"
    echo
    read -p "请输入选项: " choice
    
    case $choice in
        1)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be6500.sh"
            fi
        ;;
        2)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be9300.sh"
            fi
        ;;
        3)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "be3600.sh"
            fi
        ;;
        4)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mt5000.sh"
            fi
        ;;
        5)
            download_and_run_script "mt3600.sh"
        ;;
        6)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mudi7.sh"
            fi
        ;;
        7 | 8 | 9)
            download_and_run_script "gl-inet.sh"
        ;;
        10 | 11)
            download_and_run_script "gl-inet-op24.sh"
        ;;
        12)
            download_and_run_script "gl-inet-op25.sh"
        ;;
        13)
            download_and_run_script "mt-3000/mt3000.sh"
        ;;
        14)
            if grep -q "25\." /etc/openwrt_release 2>/dev/null; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "mt3600.sh"
            fi
        ;;
        15)
            download_and_run_script "gl-inet-op25.sh"
        ;;
        16)
            if command -v apk > /dev/null 2>&1; then
                download_and_run_script "gl-inet-op25.sh"
            else
                download_and_run_script "gl-inet-op24.sh"
            fi
        ;;
        q | Q)
            echo "退出"
            exit 0
        ;;
        *)
            red "无效选项，请重新选择"
        ;;
    esac
}

## 主菜单
show_main_menu() {
    gl_name=$(get_router_name)
    clear
    echo "***********************************************************************"
    echo "*                                                                     *"
    echo "*           GL-iNet 路由器一键安装工具箱 by @wukongdaily              *"
    echo "*                                                                     *"
    echo "***********************************************************************"
    echo
    green "当前路由器型号: $gl_name"
    echo
    echo "支持以下操作:"
    echo
    light_magenta " A. 自动检测并运行对应脚本 (推荐)"
    light_magenta " B. 手动选择机型"
    echo
    echo " Q. 退出"
    echo
}

## 机型白名单：仅支持 GL.iNet 指定机型（与 lib/lib-common.sh 的 SUPPORTED_MODELS 保持同步）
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

if ! check_model_supported; then
    exit 1
fi

## 主循环
while true; do
    show_main_menu
    echo
    read -p "请输入选项: " main_choice
    
    case $main_choice in
        a | A)
            auto_detect_and_run
        ;;
        b | B)
            select_model
        ;;
        q | Q)
            echo "退出"
            exit 0
        ;;
        *)
            red "无效选项，请重新选择"
        ;;
    esac
    
    echo
    read -p "按 Enter 键返回主菜单..."
done