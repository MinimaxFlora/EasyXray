#!/bin/bash
# shellcheck disable=SC2016
# Unit tests for the entrypoint renderer, manage.sh helpers and
# repository hygiene. A stub xray binary keeps these runnable
# anywhere, without Docker.
set -u
cd "$(dirname "$0")/.." || exit 1

PASS=0
FAIL=0
ok() {
    PASS=$((PASS + 1))
    printf 'ok %s\n' "$1"
}
bad() {
    FAIL=$((FAIL + 1))
    printf 'FAIL %s\n' "$1"
}
check() {
    local label="$1"
    shift
    if "$@" >/dev/null 2>&1; then ok "$label"; else bad "$label"; fi
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cat >"$TMP/xray" <<'STUB'
#!/bin/sh
case "$1" in
    version) echo "Xray 26.11.9 (stub)" ;;
    uuid) cat /proc/sys/kernel/random/uuid ;;
    x25519)
        echo "PrivateKey: PRIVKEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        echo "Password (PublicKey): PUBKEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        ;;
    vlessenc)
        cat <<'EOF'
Choose one Authentication to use, do not mix them.

Authentication: X25519, not Post-Quantum
"decryption": "mlkem768x25519plus.native.600s.DECX25519"
"encryption": "mlkem768x25519plus.native.0rtt.ENCX25519"

Authentication: ML-KEM-768, Post-Quantum
"decryption": "mlkem768x25519plus.native.600s.DECMLKEM768"
"encryption": "mlkem768x25519plus.native.0rtt.ENCMLKEM768"
EOF
        ;;
    run) exit 0 ;;
    *) exit 1 ;;
esac
STUB
chmod +x "$TMP/xray"

run_entrypoint() {
    DATA_DIR="$1" XRAY_BIN="$TMP/xray" SERVER_ADDR=127.0.0.1 \
        CERT_HOST=127.0.0.1 VLESS_ENC="$2" HY2_HOP_RANGE=2800-3500 \
        sh docker/entrypoint.sh keygen >"$1/out.log" 2>&1
}

for enc in x25519-native x25519-xorpub x25519-random \
    mlkem768-native mlkem768-xorpub mlkem768-random; do
    d="$TMP/$enc"
    mkdir -p "$d/certs"
    echo cert >"$d/certs/fullchain.pem"
    echo key >"$d/certs/privkey.pem"
    mode="${enc##*-}"
    check "$enc renders" run_entrypoint "$d" "$enc"
    check "$enc server mode" grep -q "mlkem768x25519plus\\.$mode\\.600s" "$d/server.json"
    check "$enc client mode" grep -q "mlkem768x25519plus\\.$mode\\.0rtt" "$d/client.json"
    check "$enc hy2 inbound" grep -q '"protocol": "hysteria"' "$d/server.json"
    check "$enc hy2 link mport" grep -q 'mport=2800-3500' "$d/hy2-link.txt"
    check "$enc two links" test "$(wc -l <"$d/links.txt")" = "2"
    check "$enc keys 0600" test "$(stat -c %a "$d/keys.env")" = "600"
done

check "x25519 pair selected" grep -q 'DECX25519' "$TMP/x25519-native/server.json"
check "mlkem768 pair selected" grep -q 'DECMLKEM768' "$TMP/mlkem768-native/server.json"
check "both pairs stored" grep -q 'DEC_X25519' "$TMP/mlkem768-native/keys.env"
check "hy2 auth stored" grep -q 'HY2_AUTH' "$TMP/mlkem768-native/keys.env"
check "server.json 0600" test "$(stat -c %a "$TMP/mlkem768-random/server.json")" = "600"
check "links 0600" test "$(stat -c %a "$TMP/mlkem768-random/links.txt")" = "600"
check "info 0600" test "$(stat -c %a "$TMP/mlkem768-random/connection-info.txt")" = "600"

d="$TMP/default-enc"
mkdir -p "$d/certs"
echo cert >"$d/certs/fullchain.pem"
echo key >"$d/certs/privkey.pem"
check "default enc renders" env DATA_DIR="$d" XRAY_BIN="$TMP/xray" \
    SERVER_ADDR=127.0.0.1 CERT_HOST=127.0.0.1 HY2_HOP_RANGE=2800-3500 \
    sh docker/entrypoint.sh keygen
check "default enc is mlkem768 random" grep -q \
    'mlkem768x25519plus\.random\.600s\.DECMLKEM768' "$d/server.json"

d="$TMP/nocert"
mkdir -p "$d"
check "nocert renders" run_entrypoint "$d" mlkem768-random
check "nocert has no hy2 inbound" bash -c \
    "! grep -q '\"protocol\": \"hysteria\"' '$d/server.json'"
check "nocert has no hy2 link" test ! -e "$d/hy2-link.txt"
check "nocert one link" test "$(wc -l <"$d/links.txt")" = "1"

# Pre-EasyXray keys.env upgrades in place; deployed clients stay valid.
d="$TMP/legacy"
mkdir -p "$d"
cat >"$d/keys.env" <<'EOF'
UUID='11111111-2222-3333-4444-555555555555'
SID='0123456789abcdef'
XPATH='/legacy'
SPX='/'
PRIV='PRIVKEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
PUB='PUBKEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
DEC='mlkem768x25519plus.native.600s.DECMLKEM768'
ENC='mlkem768x25519plus.native.0rtt.ENCMLKEM768'
EOF
check "legacy renders" run_entrypoint "$d" mlkem768-random
check "legacy uuid kept" grep -q '11111111-2222-3333-4444-555555555555' "$d/server.json"
check "legacy upgraded fields" grep -q 'DEC_X25519' "$d/keys.env"
check "legacy hy2 auth filled" grep -q 'HY2_AUTH' "$d/keys.env"

d="$TMP/badenc"
mkdir -p "$d"
if run_entrypoint "$d" bogus-mode; then
    bad "invalid VLESS_ENC rejected"
else
    ok "invalid VLESS_ENC rejected"
fi

# manage.sh is sourceable without running main.
check "manage.sh sourceable" bash -c 'source ./manage.sh'
check "i18n keys complete in 4 languages" bash -c '
    source ./manage.sh
    [ "${#MSG_ZH[@]}" = "${#MSG_EN[@]}" ] &&
    [ "${#MSG_ZH[@]}" = "${#MSG_RU[@]}" ] &&
    [ "${#MSG_ZH[@]}" = "${#MSG_FA[@]}" ] || exit 1
    for k in "${!MSG_ZH[@]}"; do
        [ -n "${MSG_EN[$k]:-}" ] && [ -n "${MSG_RU[$k]:-}" ] &&
        [ -n "${MSG_FA[$k]:-}" ] || exit 1
    done'
check "i18n renders each language" bash -c '
    source ./manage.sh
    UI_LANG=zh; a=$(msg menu_update)
    UI_LANG=en; b=$(msg menu_update)
    UI_LANG=ru; c=$(msg menu_update)
    UI_LANG=fa; d=$(msg menu_update)
    [ "$a" != "$b" ] && [ "$b" != "$c" ] && [ "$c" != "$d" ] && [ "$a" != "$d" ]'
check "enc menu has 6 modes" bash -c '
    source ./manage.sh
    [ "$ENC_MODES" = "mlkem768-native mlkem768-xorpub mlkem768-random x25519-native x25519-xorpub x25519-random" ]'
check "valid_port accepts 443" bash -c 'source ./manage.sh; valid_port 443'
check "valid_port rejects 0" bash -c 'source ./manage.sh; ! valid_port 0'
check "valid_port rejects text" bash -c 'source ./manage.sh; ! valid_port abc'
check "valid_hop_range accepts range" bash -c \
    'source ./manage.sh; valid_hop_range 2800-3500'
check "valid_hop_range rejects reversed" bash -c \
    'source ./manage.sh; ! valid_hop_range 3500-2800'
check "first_free_port falls forward" bash -c '
    source ./manage.sh
    port_in_use() { [ "$2" = 443 ] || [ "$2" = 8443 ]; }
    [ "$(first_free_port tcp 443)" = 9443 ]'
check "first_free_port skips reserved" bash -c '
    source ./manage.sh
    port_in_use() { return 1; }
    [ "$(first_free_port tcp 8443 8443)" = 443 ]'
check "first_free_port udp independent" bash -c '
    source ./manage.sh
    port_in_use() { [ "$1" = udp ] && [ "$2" = 443 ]; }
    [ "$(first_free_port udp 443)" = 8443 ]'

check "menu has exactly 4 items" bash -c \
    'test "$(grep -cE "menu_item [1-4] .* menu_(update|enc|info|exit)" manage.sh)" = 4'
check "no removed management commands" bash -c \
    '! grep -nE "do_uninstall|do_rotate|do_backup|SHOW_MENU|manage\.sh (cert|sub|client|status|log)" manage.sh install.sh'
check "no domain certificate option" bash -c \
    '! grep -niE "domain certificate|域名证书|CERT_MODE|ask.*domain" manage.sh install.sh'
check "fixed IP certificate issuance" grep -q \
    'certificate-profile shortlived' manage.sh
check "daily renew cron" grep -q '/etc/cron.d/easyxray-cert' manage.sh
check "acme own cron disabled" grep -q 'uninstall-cronjob' manage.sh
check "renew before 2 days left" grep -q 'checkend 172800' manage.sh
check "port 80 freed and restored" bash -c \
    'grep -q free_port_80 manage.sh && grep -q restore_port_80 manage.sh'
check "language picker in install.sh" bash -c \
    'grep -q Русский install.sh && grep -q فارسی install.sh'
check "language persisted" grep -q 'env_set UI_LANG' manage.sh
check "install dir default" grep -q '/opt/docker/EasyXray' install.sh
check "shortcut EasyXray and easyxray" bash -c \
    'grep -q "for name in EasyXray easyxray" manage.sh'
check "default enc in .env" grep -q '^VLESS_ENC=mlkem768-random' .env
check "default enc in compose" grep -q 'VLESS_ENC: ${VLESS_ENC:-mlkem768-random}' \
    docker-compose.yml
check "default enc in entrypoint" grep -q 'VLESS_ENC:-mlkem768-random' \
    docker/entrypoint.sh
check "port series" grep -q \
    'PORT_SERIES="443,8443,9443,7443,10443,4443,5443,6443"' manage.sh
check "hop rule present" grep -q 'setup_hop_rule' manage.sh
check "hop range not published" bash -c \
    '! grep -q "HY2_HOP_RANGE.*udp" docker-compose.yml'
check "compose hy2 udp" grep -q 'HY2_PORT.*443/udp' docker-compose.yml
check "qr files referenced" bash -c \
    'grep -q qr-vless.png manage.sh && grep -q qr-hy2.png manage.sh'
check "subscription files referenced" bash -c \
    'grep -q "sub/urls.txt\|SUB_DIR/urls.txt" manage.sh'
check "mihomo mlkem support" grep -q 'support-x25519mlkem768: true' manage.sh
check "banner exists" test -f assets/banner.jpg
check "five READMEs" bash -c \
    'test -f README.md && test -f README_zh.md && test -f README_zh_TW.md && test -f README_ja.md && test -f README_ko.md'
check "READMEs reference banner" bash -c \
    'for f in README.md README_zh.md README_zh_TW.md README_ja.md README_ko.md; do grep -q "assets/banner.jpg" "$f" || exit 1; done'
check "no stale repo URLs" bash -c \
    "! grep -rn 'MinimaxFlora/Xray-Docker' --include='*.sh' --include='*.yml' --include='*.md' . | grep -v '^./.git/' | grep -v 'formerly\|Formerly\|renamed\|pre-rename'"

check "acme tarball install, no get.acme.sh" bash -c \
    'grep -q "acme.sh/archive/master.tar.gz" manage.sh && ! grep -q "get.acme.sh" manage.sh'
check "acme deps socat and cron" bash -c \
    'grep -q "install_pkg socat" manage.sh && grep -q "install_pkg cron" manage.sh'
check "info box has subscriptions and paths only" bash -c \
    'sed -n "/^show_info()/,/^}/p" manage.sh | grep -q "sub_base64" &&
     sed -n "/^show_info()/,/^}/p" manage.sh | grep -q "f_links" &&
     ! sed -n "/^show_info()/,/^}/p" manage.sh | grep -q "ANSIUTF8" &&
     ! grep -q "show_qr" manage.sh'
check "language asked on install" bash -c \
    'grep -q "Select language" install.sh && grep -q "Select language" manage.sh'
check "subscription www readable by nginx worker" \
    grep -q 'chown -R 101:101 "$SUB_DIR/www"' manage.sh
check "mihomo hop-interval is plain seconds" bash -c \
    'grep -q "hop-interval: 30$" manage.sh && ! grep -q "hop-interval: 30s" manage.sh'
check "node names carry protocol" bash -c \
    'grep -q "name}-VLESS" manage.sh && grep -q "name}-Hysteria2" manage.sh &&
     grep -q "_name_enc}-VLESS" docker/entrypoint.sh &&
     grep -q "_name_enc}-Hysteria2" docker/entrypoint.sh'
check "subscription profile named" bash -c \
    'grep -q "profile-title" manage.sh && grep -q "Content-Disposition" manage.sh'
check "encryption menu offers six modes" bash -c \
    'test "$(grep -cE "menu_item [1-6] .* enc_" manage.sh)" = 6 &&
     grep -q "x25519-random" manage.sh'

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" = "0" ]
