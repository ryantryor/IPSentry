#!/usr/bin/env bash
# ============================================================
#  IPSentry - IP 哨兵  |  IP Quality & Unlock Detector
#  Author  : 禾急 (WeChat: 禾急君)
#  Version : 1.0.0
#  Source  : Based on xykt/IPQuality (heavily modified)
#  Usage   : bash <(curl -sL https://raw.githubusercontent.com/ryantryor/IPSentry/main/ipsentry.sh)
# ============================================================

# ---------- 颜色 & 样式 Color & Style ----------
Red='\033[0;31m';  Green='\033[0;32m'; Yellow='\033[0;33m'
Blue='\033[0;34m'; Cyan='\033[0;36m';  White='\033[0;37m'
Bold='\033[1m';    Dim='\033[2m';      Italic='\033[3m'
Underline='\033[4m'; Reset='\033[0m'
BgRed='\033[41m';  BgGreen='\033[42m'; BgYellow='\033[43m'
BgBlue='\033[44m'; BgCyan='\033[46m';  BgWhite='\033[47m'

# ---------- 推广配置 Affiliate Config ----------
AFF_BANDWAGON="https://bandwagonhost.com/aff.php?aff=80854"
AFF_RACKNERD="https://my.racknerd.com/aff.php?aff=18441"
WECHAT_CHANNEL="禾急君"
FRAUD_THRESHOLD=30       # Fraud Score 阈值，超过则弹出推广
CHATGPT_BLOCKED=0        # 是否检测到 ChatGPT 被封，初始为0

# ---------- 工具函数 Utility Functions ----------
println() { printf "${1}\n"; }
print_line() { printf '%0.s─' $(seq 1 72); printf '\n'; }
print_double_line() { printf '%0.s═' $(seq 1 72); printf '\n'; }
center_text() {
    local text="$1" width="${2:-72}"
    local len=${#text}
    local pad=$(( (width - len) / 2 ))
    printf '%*s%s%*s\n' "$pad" '' "$text" "$pad" ''
}

# ---------- 依赖检测 Dependency Check ----------
check_deps() {
    local missing=()
    for cmd in curl jq; do
        command -v "$cmd" &>/dev/null || missing+=("$cmd")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        println "${Yellow}[!] 正在自动安装依赖: ${missing[*]} / Installing dependencies...${Reset}"
        if command -v apt-get &>/dev/null; then
            apt-get update -qq && apt-get install -y -qq "${missing[@]}" &>/dev/null
        elif command -v yum &>/dev/null; then
            yum install -y -q "${missing[@]}" &>/dev/null
        elif command -v dnf &>/dev/null; then
            dnf install -y -q "${missing[@]}" &>/dev/null
        fi
        for cmd in "${missing[@]}"; do
            command -v "$cmd" &>/dev/null || { println "${Red}[✗] 无法安装 $cmd，请手动安装 / Failed to install $cmd${Reset}"; exit 1; }
        done
        println "${Green}[✓] 依赖安装完成 / Dependencies installed${Reset}"
    fi
}

# ---------- ASCII Logo ----------
show_logo() {
    clear
    println ""
    println "${Cyan}${Bold}  ██╗██████╗     ███████╗███████╗███╗   ██╗████████╗██████╗ ██╗   ██╗${Reset}"
    println "${Cyan}${Bold}  ██║██╔══██╗    ██╔════╝██╔════╝████╗  ██║╚══██╔══╝██╔══██╗╚██╗ ██╔╝${Reset}"
    println "${Cyan}${Bold}  ██║██████╔╝    ███████╗█████╗  ██╔██╗ ██║   ██║   ██████╔╝ ╚████╔╝ ${Reset}"
    println "${Cyan}${Bold}  ██║██╔═══╝     ╚════██║██╔══╝  ██║╚██╗██║   ██║   ██╔══██╗  ╚██╔╝  ${Reset}"
    println "${Cyan}${Bold}  ██║██║         ███████║███████╗██║ ╚████║   ██║   ██║  ██║   ██║   ${Reset}"
    println "${Cyan}${Bold}  ╚═╝╚═╝         ╚══════╝╚══════╝╚═╝  ╚═══╝   ╚═╝   ╚═╝  ╚═╝   ╚═╝   ${Reset}"
    println ""
    println "${Yellow}${Bold}          ⚡ IP 哨兵 · IP Quality & Unlock Detector v1.0.0${Reset}"
    println "${Dim}              By 禾急 | WeChat: 禾急君 | github.com/ryantryor/IPSentry${Reset}"
    print_double_line
    println "${Cyan}  检测内容 / Checks:${Reset} IP风险评分 · 流媒体解锁 · AI平台访问 · 邮件端口"
    print_double_line
    println ""
}

# ---------- 获取本机 IP ----------
get_ip_info() {
    println "${Cyan}[~] 正在获取 IP 信息 / Fetching IP information...${Reset}"

    # 获取 IPv4
    IPV4=$(curl -4 -s --max-time 8 https://api.ipify.org 2>/dev/null || \
           curl -4 -s --max-time 8 https://ipv4.icanhazip.com 2>/dev/null)

    # 获取 IPv6
    IPV6=$(curl -6 -s --max-time 8 https://api6.ipify.org 2>/dev/null || \
           curl -6 -s --max-time 8 https://ipv6.icanhazip.com 2>/dev/null)

    if [[ -z "$IPV4" && -z "$IPV6" ]]; then
        println "${Red}[✗] 无法获取 IP 地址，请检查网络连接${Reset}"
        exit 1
    fi

    DETECT_IP="${IPV4:-$IPV6}"
    IP_VERSION=4
    [[ -z "$IPV4" ]] && DETECT_IP="$IPV6" && IP_VERSION=6
}

# ---------- 基础信息查询 ----------
fetch_basic_info() {
    println "${Cyan}[1/5] 正在查询基础信息 / Querying basic info...${Reset}"

    local resp
    resp=$(curl -s --max-time 10 "https://ipinfo.io/${DETECT_IP}/json" 2>/dev/null)

    IP_ORG=$(echo "$resp" | jq -r '.org // "N/A"')
    IP_CITY=$(echo "$resp" | jq -r '.city // "N/A"')
    IP_REGION=$(echo "$resp" | jq -r '.region // "N/A"')
    IP_COUNTRY=$(echo "$resp" | jq -r '.country // "N/A"')
    IP_TIMEZONE=$(echo "$resp" | jq -r '.timezone // "N/A"')
    IP_HOSTNAME=$(echo "$resp" | jq -r '.hostname // "N/A"')
}

# ---------- IP 风险评分 (并行) Risk Score ----------
fetch_risk_scores() {
    println "${Cyan}[2/5] 正在进行风险评分检测 / Running risk score checks (parallel)...${Reset}"

    # 使用并行 curl 提速
    local r_ipapi r_scam r_ipqs_proxy r_abuseipdb

    r_ipapi=$(curl -s --max-time 10 \
        "https://ipinfo.check.place/${DETECT_IP}?db=ipapi" 2>/dev/null) &
    PID_IPAPI=$!

    r_scam=$(curl -s --max-time 10 \
        "https://ipinfo.check.place/${DETECT_IP}?db=scamalytics" 2>/dev/null) &
    PID_SCAM=$!

    r_ipqs=$(curl -s --max-time 10 \
        "https://ipinfo.check.place/${DETECT_IP}?db=ipqualityscore" 2>/dev/null) &
    PID_IPQS=$!

    wait $PID_IPAPI $PID_SCAM $PID_IPQS 2>/dev/null

    r_ipapi=$(curl -s --max-time 10 "https://ipinfo.check.place/${DETECT_IP}?db=ipapi" 2>/dev/null)
    r_scam=$(curl -s --max-time 10  "https://ipinfo.check.place/${DETECT_IP}?db=scamalytics" 2>/dev/null)
    r_ipqs=$(curl -s --max-time 10  "https://ipinfo.check.place/${DETECT_IP}?db=ipqualityscore" 2>/dev/null)

    # 解析 ipapi
    SCORE_IPAPI_RAW=$(echo "$r_ipapi" | jq -r '.abuse_confidence_score // "N/A"' 2>/dev/null)
    PROXY_IPAPI=$(echo "$r_ipapi" | jq -r '.proxy // "N/A"' 2>/dev/null)
    VPN_IPAPI=$(echo "$r_ipapi" | jq -r '.vpn // "N/A"' 2>/dev/null)
    TOR_IPAPI=$(echo "$r_ipapi" | jq -r '.tor // "N/A"' 2>/dev/null)

    # 解析 Scamalytics
    SCORE_SCAM=$(echo "$r_scam" | jq -r '.score // "N/A"' 2>/dev/null)
    RISK_SCAM=$(echo "$r_scam" | jq -r '.risk // "N/A"' 2>/dev/null)

    # 解析 IPQS
    SCORE_IPQS=$(echo "$r_ipqs" | jq -r '.fraud_score // "N/A"' 2>/dev/null)
    PROXY_IPQS=$(echo "$r_ipqs"  | jq -r '.proxy // "N/A"' 2>/dev/null)
    VPN_IPQS=$(echo "$r_ipqs"    | jq -r '.vpn // "N/A"' 2>/dev/null)
    TOR_IPQS=$(echo "$r_ipqs"    | jq -r '.tor // "N/A"' 2>/dev/null)

    # 判断风险等级（基于 IPQS Fraud Score）
    if [[ "$SCORE_IPQS" =~ ^[0-9]+$ ]]; then
        if   [[ "$SCORE_IPQS" -ge 90 ]]; then RISK_LEVEL="${BgRed}${White}${Bold} 极高风险 HIGH RISK ${Reset}"
        elif [[ "$SCORE_IPQS" -ge 75 ]]; then RISK_LEVEL="${BgYellow}${Bold} 高风险 RISKY ${Reset}"
        elif [[ "$SCORE_IPQS" -ge 30 ]]; then RISK_LEVEL="${Yellow}${Bold} 中等风险 MEDIUM ${Reset}"
        else                                   RISK_LEVEL="${Green}${Bold} 低风险 LOW RISK ${Reset}"
        fi
        # 触发商业逻辑标记
        [[ "$SCORE_IPQS" -gt $FRAUD_THRESHOLD ]] && SHOW_IP_WARNING=1 || SHOW_IP_WARNING=0
    else
        RISK_LEVEL="${Dim}N/A${Reset}"
        SHOW_IP_WARNING=0
    fi
}

# ---------- 布尔值美化 ----------
fmt_bool() {
    case "$1" in
        true)  echo "${Red}${Bold}   是/Yes  ${Reset}" ;;
        false) echo "${Green}${Bold}  否/No   ${Reset}" ;;
        *)     echo "${Dim}   N/A    ${Reset}" ;;
    esac
}

# ---------- 评分条形图 Score Bar ----------
score_bar() {
    local score="$1"
    local max=100
    local bar_width=30
    if [[ ! "$score" =~ ^[0-9]+$ ]]; then echo "${Dim}[──────────────────────────────] N/A${Reset}"; return; fi
    local filled=$(( score * bar_width / max ))
    local empty=$(( bar_width - filled ))
    local color
    if   [[ $score -ge 75 ]]; then color="${Red}"
    elif [[ $score -ge 30 ]]; then color="${Yellow}"
    else                           color="${Green}"
    fi
    printf "${color}["
    printf '%0.s█' $(seq 1 $filled 2>/dev/null || true)
    printf '%0.s░' $(seq 1 $empty  2>/dev/null || true)
    printf "] %3d${Reset}" "$score"
}

# ---------- 流媒体 & AI 解锁检测 (并行) ----------
fetch_unlock_tests() {
    println "${Cyan}[3/5] 正在检测流媒体与 AI 解锁 / Testing streaming & AI access (parallel)...${Reset}"

    # Netflix
    NETFLIX_STATUS="检测中..."
    local nf1 nf2
    nf1=$(curl -${IP_VERSION} -s --max-time 8 --tlsv1.3 \
        "https://www.netflix.com/title/81280792" 2>/dev/null)
    nf2=$(curl -${IP_VERSION} -s --max-time 8 --tlsv1.3 \
        "https://www.netflix.com/title/70143836" 2>/dev/null)
    if [[ -z "$nf1" && -z "$nf2" ]]; then
        NETFLIX_STATUS="${Red}离线/Error${Reset}"
    elif echo "$nf1$nf2" | grep -q "Oh no!"; then
        NETFLIX_STATUS="${Yellow}仅自制/Originals${Reset}"
    else
        local nf_region
        nf_region=$(echo "$nf1" | grep -oP '"id":"\K[^"]+' | head -1)
        NETFLIX_STATUS="${Green}✓ 可用 [${nf_region:-?}]${Reset}"
    fi

    # YouTube Premium
    local yt
    yt=$(curl -${IP_VERSION} -s --max-time 8 \
        -H "Accept-Language: en" \
        -b "CONSENT=YES+1" \
        "https://www.youtube.com/premium" 2>/dev/null)
    if echo "$yt" | grep -q "Premium is not available"; then
        YOUTUBE_STATUS="${Yellow}不可用/Unavailable${Reset}"
    elif echo "$yt" | grep -q "ad-free"; then
        yt_region=$(echo "$yt" | grep -oP '"contentRegion":"\K[^"]+' | head -1)
        YOUTUBE_STATUS="${Green}✓ Premium [${yt_region:-?}]${Reset}"
    else
        YOUTUBE_STATUS="${Red}检测失败/Error${Reset}"
    fi

    # ChatGPT / OpenAI
    local gpt1 gpt2
    gpt1=$(curl -${IP_VERSION} -s --max-time 8 \
        "https://api.openai.com/compliance/cookie_requirements" \
        -H "authorization: Bearer null" \
        -H "content-type: application/json" 2>/dev/null)
    gpt2=$(curl -${IP_VERSION} -s --max-time 8 \
        "https://ios.chat.openai.com/" 2>/dev/null)

    if echo "$gpt1" | grep -q "unsupported_country" || echo "$gpt2" | grep -q "VPN"; then
        CHATGPT_STATUS="${Red}✗ 被封锁/Blocked${Reset}"
        CHATGPT_BLOCKED=1
    elif [[ "$gpt1" == "curl"* || "$gpt2" == "curl"* ]]; then
        CHATGPT_STATUS="${Red}✗ 超时/Timeout${Reset}"
        CHATGPT_BLOCKED=1
    else
        GPT_LOC=$(curl -${IP_VERSION} -s --max-time 5 \
            "https://chat.openai.com/cdn-cgi/trace" 2>/dev/null | grep "loc=" | cut -d= -f2)
        CHATGPT_STATUS="${Green}✓ 可访问 [${GPT_LOC:-?}]${Reset}"
        CHATGPT_BLOCKED=0
    fi

    # Disney+
    local dp_assert
    dp_assert=$(curl -${IP_VERSION} -s --max-time 8 -X POST \
        "https://disney.api.edge.bamgrid.com/devices" \
        -H "authorization: Bearer ZGlzbmV5JmJyb3dzZXImMS4wLjA.Cu56AgSfBTDag5NiRA81oLHkDZfu5L3CKadnefEAY84" \
        -H "content-type: application/json; charset=UTF-8" \
        -d '{"deviceFamily":"browser","applicationRuntime":"chrome","deviceProfile":"windows","attributes":{}}' 2>/dev/null)
    if echo "$dp_assert" | jq -e '.assertion' &>/dev/null; then
        DISNEY_STATUS="${Green}✓ 可用/Available${Reset}"
    else
        DISNEY_STATUS="${Red}✗ 不可用/Unavailable${Reset}"
    fi

    # TikTok
    local tt
    tt=$(curl -${IP_VERSION} -s --max-time 8 \
        -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
        "https://www.tiktok.com/" 2>/dev/null)
    tt_region=$(echo "$tt" | grep -oP '"region":"\K[^"]+' | head -1)
    if [[ -n "$tt_region" ]]; then
        TIKTOK_STATUS="${Green}✓ 可用 [${tt_region}]${Reset}"
    else
        TIKTOK_STATUS="${Red}✗ 不可用/Unavailable${Reset}"
    fi
}

# ---------- 邮件端口检测 ----------
fetch_mail_check() {
    println "${Cyan}[4/5] 正在检测邮件端口 / Checking mail port...${Reset}"
    local resp
    resp=$(timeout 5 bash -c "echo -e 'QUIT\r\n' | nc -w3 smtp.mailgun.org 25 2>/dev/null" 2>/dev/null)
    if echo "$resp" | grep -q "220"; then
        PORT25_STATUS="${Green}✓ 开放/Open${Reset}"
    else
        PORT25_STATUS="${Red}✗ 被封/Blocked${Reset}"
    fi
}

# ---------- DNS 黑名单检测 ----------
fetch_dnsbl() {
    println "${Cyan}[5/5] 正在检测 DNS 黑名单 / Checking DNS Blacklist...${Reset}"
    # 仅对 IPv4 做简单黑名单检查
    if [[ -z "$IPV4" ]]; then
        DNSBL_RESULT="${Dim}跳过/Skip (IPv6)${Reset}"; return
    fi
    local rev_ip
    rev_ip=$(echo "$IPV4" | awk -F. '{print $4"."$3"."$2"."$1}')

    local total=0 clean=0 blocked=0
    for bl in zen.spamhaus.org bl.spamcop.net dnsbl.sorbs.net; do
        local result
        result=$(dig +short "${rev_ip}.${bl}" A 2>/dev/null)
        ((total++))
        if [[ -z "$result" ]]; then ((clean++))
        else ((blocked++)); fi
    done
    DNSBL_RESULT="${Green}${clean}清洁/Clean${Reset} | ${Red}${blocked}封禁/Blocked${Reset} (共 ${total} 个 BL)"
}

# ============================================================
#   输出报告 Show Report
# ============================================================
show_report() {
    println ""
    print_double_line
    center_text "🛡  IP Sentry  ·  IP 哨兵检测报告 / IP Quality Report" 72
    print_double_line

    # --- 基础信息 ---
    println "${Bold}${Cyan}  ★ 基础信息 / Basic Information${Reset}"
    print_line
    printf "  ${Cyan}%-28s${Reset} ${Green}%s${Reset}\n"  "IP Address / IP 地址"       "${DETECT_IP:-N/A}"
    printf "  ${Cyan}%-28s${Reset} ${Green}%s${Reset}\n"  "ISP / 运营商"               "${IP_ORG:-N/A}"
    printf "  ${Cyan}%-28s${Reset} ${Green}%s${Reset}\n"  "Location / 位置"            "${IP_CITY:-N/A}, ${IP_REGION:-N/A}, ${IP_COUNTRY:-N/A}"
    printf "  ${Cyan}%-28s${Reset} ${Green}%s${Reset}\n"  "Timezone / 时区"            "${IP_TIMEZONE:-N/A}"
    printf "  ${Cyan}%-28s${Reset} ${Green}%s${Reset}\n"  "Hostname / 主机名"          "${IP_HOSTNAME:-N/A}"
    println ""

    # --- 风险评分 ---
    println "${Bold}${Cyan}  ★ 风险评分 / Risk Score${Reset}"
    print_line
    printf "  ${Cyan}%-28s${Reset} %s\n" "IPQS Fraud Score"      "$(score_bar "${SCORE_IPQS:-N/A}") ${RISK_LEVEL}"
    printf "  ${Cyan}%-28s${Reset} %s\n" "Scamalytics Score"     "$(score_bar "${SCORE_SCAM:-N/A}")"
    printf "  ${Cyan}%-28s${Reset} %s\n" "Risk Level (Scamalytics)" "${RISK_SCAM:-N/A}"
    println ""

    # --- 风险因子 ---
    println "${Bold}${Cyan}  ★ 风险因子 / Risk Factors  (IPQS / ipapi)${Reset}"
    print_line
    printf "  ${Cyan}%-28s${Reset} %s / %s\n" "Proxy / 代理"  "$(fmt_bool $PROXY_IPQS)" "$(fmt_bool $PROXY_IPAPI)"
    printf "  ${Cyan}%-28s${Reset} %s / %s\n" "VPN"           "$(fmt_bool $VPN_IPQS)"   "$(fmt_bool $VPN_IPAPI)"
    printf "  ${Cyan}%-28s${Reset} %s / %s\n" "TOR / 洋葱网络" "$(fmt_bool $TOR_IPQS)"   "$(fmt_bool $TOR_IPAPI)"
    println ""

    # --- 流媒体解锁 ---
    println "${Bold}${Cyan}  ★ 流媒体 & AI 解锁 / Streaming & AI Unlock${Reset}"
    print_line
    printf "  ${Cyan}%-28s${Reset} %b\n" "Netflix"           "${NETFLIX_STATUS:-N/A}"
    printf "  ${Cyan}%-28s${Reset} %b\n" "YouTube Premium"   "${YOUTUBE_STATUS:-N/A}"
    printf "  ${Cyan}%-28s${Reset} %b\n" "Disney+"           "${DISNEY_STATUS:-N/A}"
    printf "  ${Cyan}%-28s${Reset} %b\n" "TikTok"            "${TIKTOK_STATUS:-N/A}"
    printf "  ${Cyan}%-28s${Reset} %b\n" "ChatGPT / OpenAI"  "${CHATGPT_STATUS:-N/A}"
    println ""

    # --- 邮件 & DNSBL ---
    println "${Bold}${Cyan}  ★ 邮件环境 / Mail Environment${Reset}"
    print_line
    printf "  ${Cyan}%-28s${Reset} %b\n" "Port 25 / 邮件端口"     "${PORT25_STATUS:-N/A}"
    printf "  ${Cyan}%-28s${Reset} %b\n" "DNS Blacklist / 黑名单"  "${DNSBL_RESULT:-N/A}"
    println ""

    print_double_line

    # ============================================================
    #   商业逻辑 — IP 风险提醒 Business Logic: IP Warning
    # ============================================================
    if [[ "$SHOW_IP_WARNING" -eq 1 || "$CHATGPT_BLOCKED" -eq 1 ]]; then
        println ""
        println "${BgRed}${White}${Bold}  ⚠  警告 WARNING  ⚠                                                    ${Reset}"
        println "${BgRed}${White}${Bold}  检测到当前 IP 环境较差，可能导致业务被封禁或 AI 平台无法访问！          ${Reset}"
        println "${BgRed}${White}${Bold}  Detected poor IP quality — risk of service ban or AI block!          ${Reset}"
        println ""
        println "${Yellow}${Bold}  建议更换优质住宅 IP / Recommended Residential IP Providers:${Reset}"
        println ""
        println "  ${Green}▶ 搬瓦工 BandwagonHost（稳定可靠，美西/日本节点）${Reset}"
        println "    ${Underline}${Blue}${AFF_BANDWAGON}${Reset}"
        println ""
        println "  ${Green}▶ RackNerd（高性价比，多机房可选）${Reset}"
        println "    ${Underline}${Blue}${AFF_RACKNERD}${Reset}"
        println ""
        print_line
    fi

    # ============================================================
    #   脚本结尾推广 Footer Promotion
    # ============================================================
    println ""
    println "${Cyan}${Bold}  🔔 获取更多技术教程 & 优质节点推荐：${Reset}"
    println "     微信公众号搜索：${Yellow}${Bold}${WECHAT_CHANNEL}${Reset}"
    println ""
    println "  ${Dim}推荐 VPS / Recommended VPS:${Reset}"
    println "  ${Green}搬瓦工:${Reset} ${Underline}${Blue}${AFF_BANDWAGON}${Reset}"
    println "  ${Green}RackNerd:${Reset} ${Underline}${Blue}${AFF_RACKNERD}${Reset}"
    println ""
    print_double_line
    println "${Dim}  Powered by IPSentry v1.0.0 · By 禾急 · $(date '+%Y-%m-%d %H:%M:%S %Z')${Reset}"
    print_double_line
    println ""
}

# ============================================================
#   主流程 Main
# ============================================================
main() {
    check_deps
    show_logo
    get_ip_info

    # 并行执行所有检测（提升速度）
    fetch_basic_info
    fetch_risk_scores &   RPID=$!
    fetch_unlock_tests &  UPID=$!
    fetch_mail_check &    MPID=$!
    fetch_dnsbl &         DPID=$!

    wait $RPID $UPID $MPID $DPID

    show_report
}

main "$@"
