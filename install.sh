#!/bin/bash
# EasyXray bootstrap: choose the UI language, download the runtime
# files to /opt/docker/EasyXray, then hand over to manage.sh install.
#   curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
#   curl -fsSL .../install.sh | sudo bash -s -- --auto   # Chinese, no prompts
# License: MIT
set -uo pipefail

REPO="MinimaxFlora/EasyXray"
BRANCH="${EASYXRAY_BRANCH:-main}"
TARGET="${EASYXRAY_HOME:-/opt/docker/EasyXray}"
AUTO=0
for arg in "$@"; do
    case "$arg" in
    --auto | -y | --yes) AUTO=1 ;;
    esac
done

if [ "$(id -u)" != "0" ]; then
    echo "Please run as root: curl -fsSL https://raw.githubusercontent.com/${REPO}/${BRANCH}/install.sh | sudo bash" >&2
    exit 1
fi

# A saved language wins, so reruns never ask again.
UI_LANG=""
if [ -f "$TARGET/.env" ]; then
    UI_LANG=$(grep -E '^UI_LANG=' "$TARGET/.env" 2>/dev/null | tail -n1 | cut -d= -f2-)
fi
case "$UI_LANG" in
zh | en | ru | fa) ;;
*) UI_LANG="" ;;
esac

if [ -z "$UI_LANG" ]; then
    if [ "$AUTO" = "1" ] || [ ! -r /dev/tty ]; then
        UI_LANG="zh"
    else
        {
            echo "EasyXray"
            echo "1) 中文"
            echo "2) English"
            echo "3) Русский"
            echo "4) فارسی"
            printf '请选择语言 / Select language [1-4]: '
        } >/dev/tty
        choice=""
        IFS= read -r choice </dev/tty || choice=""
        case "$choice" in
        2) UI_LANG="en" ;;
        3) UI_LANG="ru" ;;
        4) UI_LANG="fa" ;;
        *) UI_LANG="zh" ;;
        esac
    fi
fi

# Migrate older install locations so keys and data survive the move.
if [ -z "${EASYXRAY_HOME:-}" ] && [ ! -d "$TARGET" ]; then
    for old in /root/EasyXray /root/Xray-Docker; do
        if [ -d "$old" ]; then
            mkdir -p "$(dirname "$TARGET")"
            mv "$old" "$TARGET"
            break
        fi
    done
fi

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
command -v curl >/dev/null 2>&1 || {
    echo "curl is required" >&2
    exit 1
}

mkdir -p "$TARGET"
BASE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
for f in docker-compose.yml manage.sh; do
    curl -fsSL --retry 3 --connect-timeout 15 "${BASE_URL}/${f}" -o "$TARGET/${f}.tmp" || {
        echo "Failed to download ${f}" >&2
        exit 1
    }
    mv -f "$TARGET/${f}.tmp" "$TARGET/${f}"
done
chmod +x "$TARGET/manage.sh"

# Prompts inside manage.sh read the terminal, not the curl pipe.
if [ "$AUTO" = "1" ]; then
    EASYXRAY_LANG="$UI_LANG" NONINTERACTIVE=1 bash "$TARGET/manage.sh" install
elif [ -r /dev/tty ]; then
    EASYXRAY_LANG="$UI_LANG" bash "$TARGET/manage.sh" install </dev/tty
else
    EASYXRAY_LANG="$UI_LANG" NONINTERACTIVE=1 bash "$TARGET/manage.sh" install
fi
