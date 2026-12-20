#!/bin/bash
# EasyXray one-click bootstrap: install Docker if needed, download
# docker-compose.yml + manage.sh + .env, then hand over to manage.sh install.
#   curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
# Overrides: EASYXRAY_HOME=/opt/easyxray  EASYXRAY_BRANCH=main
set -uo pipefail

RED='\e[1;31m'
GREEN='\e[1;32m'
YELLOW='\e[1;33m'
CYAN='\e[1;36m'
RES='\e[0m'

info() { printf "${CYAN}[信息]${RES} %s\n" "$*"; }
ok() { printf "${GREEN}[成功]${RES} %s\n" "$*"; }
warn() { printf "${YELLOW}[警告]${RES} %s\n" "$*"; }
die() {
    printf "${RED}[错误]${RES} %s\n" "$*" >&2
    exit 1
}

REPO="MinimaxFlora/EasyXray"
SELF_URL="https://raw.githubusercontent.com/${REPO}/${EASYXRAY_BRANCH:-${XRAY_BRANCH:-main}}/install.sh"
BRANCH="${EASYXRAY_BRANCH:-${XRAY_BRANCH:-main}}"
TARGET="${EASYXRAY_HOME:-${XRAY_HOME:-/opt/docker/EasyXray}}"
# Migrate older install locations so keys and data survive the move.
if [ -z "${EASYXRAY_HOME:-}${XRAY_HOME:-}" ] && [ ! -d "$TARGET" ]; then
    for old in /root/EasyXray /root/Xray-Docker; do
        if [ -d "$old" ]; then
            mkdir -p "$(dirname "$TARGET")"
            mv "$old" "$TARGET"
            info "已迁移旧安装目录：$old -> $TARGET"
            break
        fi
    done
fi
# Prompts read from /dev/tty, so curl | sudo bash stays interactive
# (port and encryption choices); --auto forces full defaults.
INTERACTIVE=1

for arg in "$@"; do
    case "$arg" in
    --auto | -y | --yes) INTERACTIVE=0 ;;
    --interactive | -i) INTERACTIVE=1 ;;
    esac
done

if [ "$(id -u)" != "0" ]; then
    if command -v sudo >/dev/null 2>&1; then
        die "请用 root 运行：curl -fsSL ${SELF_URL} | sudo bash"
    fi
    die "请用 root 运行"
fi

install_docker() {
    info "未检测到 Docker，使用官方脚本安装（https://get.docker.com）..."
    if ! command -v curl >/dev/null 2>&1; then
        if command -v apt-get >/dev/null 2>&1; then
            DEBIAN_FRONTEND=noninteractive apt-get update -y >/dev/null 2>&1
            DEBIAN_FRONTEND=noninteractive apt-get install -y curl ca-certificates >/dev/null 2>&1
        elif command -v dnf >/dev/null 2>&1; then
            dnf install -y curl ca-certificates >/dev/null 2>&1
        elif command -v yum >/dev/null 2>&1; then
            yum install -y curl ca-certificates >/dev/null 2>&1
        elif command -v apk >/dev/null 2>&1; then
            apk add --no-cache curl ca-certificates >/dev/null 2>&1
        fi
    fi
    command -v curl >/dev/null 2>&1 || die "缺少 curl，无法继续"

    curl -fsSL https://get.docker.com | sh || die "Docker 安装失败，请手动安装后重试"

    if command -v systemctl >/dev/null 2>&1; then
        systemctl enable docker >/dev/null 2>&1 || true
        systemctl start docker >/dev/null 2>&1 || true
    elif command -v rc-service >/dev/null 2>&1; then
        rc-update add docker default >/dev/null 2>&1 || true
        rc-service docker start >/dev/null 2>&1 || true
    fi

    for _ in $(seq 1 15); do
        docker info >/dev/null 2>&1 && break
        sleep 1
    done
    docker info >/dev/null 2>&1 || die "Docker 已安装但守护进程没起来（尝试 systemctl start docker）"
}

if ! command -v docker >/dev/null 2>&1; then
    install_docker
else
    info "已安装 Docker：$(docker --version)"
fi

if ! docker compose version >/dev/null 2>&1 && ! command -v docker-compose >/dev/null 2>&1; then
    info "安装 compose 插件..."
    if command -v apt-get >/dev/null 2>&1; then
        DEBIAN_FRONTEND=noninteractive apt-get install -y docker-compose-v2 >/dev/null 2>&1 ||
            DEBIAN_FRONTEND=noninteractive apt-get install -y docker-compose-plugin >/dev/null 2>&1 || true
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y docker-compose-plugin >/dev/null 2>&1 || true
    elif command -v yum >/dev/null 2>&1; then
        yum install -y docker-compose-plugin >/dev/null 2>&1 || true
    elif command -v apk >/dev/null 2>&1; then
        apk add --no-cache docker-cli-compose >/dev/null 2>&1 || true
    fi
fi

# Only the runtime files are downloaded; an existing .env is kept so
# user ports/domains are never overwritten.
BASE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
info "下载配置到 $TARGET"
mkdir -p "$TARGET"

for f in docker-compose.yml manage.sh; do
    curl -fsSL --retry 3 --connect-timeout 15 "${BASE_URL}/${f}" -o "$TARGET/${f}" ||
        die "下载 ${f} 失败"
done

if [ -f "$TARGET/.env" ]; then
    info "保留已有的 .env：$TARGET/.env"
else
    curl -fsSL --retry 3 --connect-timeout 15 "${BASE_URL}/.env" -o "$TARGET/.env" ||
        die "下载 .env 失败"
    chmod 600 "$TARGET/.env"
fi

chmod +x "$TARGET/manage.sh" 2>/dev/null || true
ok "文件已就位：$TARGET（docker-compose.yml / manage.sh / .env）"

cd "$TARGET" || die "无法进入 $TARGET"

if [ "$INTERACTIVE" = "1" ] && [ -r /dev/tty ]; then
    bash "$TARGET/manage.sh" install </dev/tty
else
    NONINTERACTIVE=1 bash "$TARGET/manage.sh" install
fi

# Shortcut so `easyxray` opens the menu from any directory.
bash "$TARGET/manage.sh" cli >/dev/null 2>&1 || warn "快捷命令安装失败（可手动：bash $TARGET/manage.sh cli）"

# Offer the menu only when a real terminal exists; never block on it.
enter_menu() {
    if [ -r /dev/tty ]; then
        printf "\n%b安装完成。按回车进入管理菜单（10 秒后自动跳过）：%b" "$GREEN" "$RES" >/dev/tty
        if IFS= read -r -t 10 _ </dev/tty; then
            exec bash "$TARGET/manage.sh" </dev/tty
        fi
        printf "\n" >/dev/tty
    fi
    echo
    echo "安装完成。以后随时打开菜单："
    echo "  cd $TARGET && sudo bash manage.sh"
}

enter_menu
