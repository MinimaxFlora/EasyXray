#!/bin/bash
# Unit tests for the entrypoint renderer and repository hygiene.
# A stub xray binary keeps these runnable anywhere, without Docker.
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
check() { # $1 = label, rest = command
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

run_entrypoint() { # $1 = data dir, $2 = VLESS_ENC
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
    check "$enc server mode" grep -q "mlkem768x25519plus\.$mode\.600s" "$d/server.json"
    check "$enc client mode" grep -q "mlkem768x25519plus\.$mode\.0rtt" "$d/client.json"
    check "$enc hy2 inbound" grep -q '"protocol": "hysteria"' "$d/server.json"
    check "$enc hy2 link" grep -q '^hysteria2://' "$d/hy2-link.txt"
    check "$enc two links" test "$(wc -l <"$d/links.txt")" = "2"
    check "$enc keys 0600" test "$(stat -c %a "$d/keys.env")" = "600"
done

check "x25519 pair selected" grep -q 'DECX25519' "$TMP/x25519-native/server.json"
check "mlkem768 pair selected" grep -q 'DECMLKEM768' "$TMP/mlkem768-native/server.json"
check "both pairs stored" grep -q 'DEC_X25519' "$TMP/mlkem768-native/keys.env"
check "hy2 auth stored" grep -q 'HY2_AUTH' "$TMP/mlkem768-native/keys.env"

# No certificate: VLESS only, no stale Hy2 link.
d="$TMP/nocert"
mkdir -p "$d"
check "nocert renders" run_entrypoint "$d" mlkem768-native
check "nocert has no hy2 inbound" bash -c "! grep -q '\"protocol\": \"hysteria\"' '$d/server.json'"
check "nocert has no hy2 link" test ! -e "$d/hy2-link.txt"
check "nocert one link" test "$(wc -l <"$d/links.txt")" = "1"

# Pre-rename keys.env (only DEC/ENC) upgrades in place, clients stay valid.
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
check "legacy renders" run_entrypoint "$d" x25519-random
check "legacy uuid kept" grep -q '11111111-2222-3333-4444-555555555555' "$d/server.json"
check "legacy upgraded fields" grep -q 'DEC_X25519' "$d/keys.env"
check "legacy mode applied" grep -q 'mlkem768x25519plus\.random\.600s' "$d/server.json"

# Invalid mode is rejected loudly instead of rendering a broken node.
d="$TMP/badenc"
mkdir -p "$d"
if run_entrypoint "$d" bogus-mode; then bad "invalid VLESS_ENC rejected"; else ok "invalid VLESS_ENC rejected"; fi

# Repository hygiene.
check "five READMEs" bash -c 'test -f README.md && test -f README_zh.md && test -f README_ja.md && test -f README_ko.md && test -f README_zh_TW.md'
check "banner exists" test -f assets/banner.jpg
check "no stale repo URLs" bash -c "! grep -rn 'MinimaxFlora/Xray-Docker' --include='*.sh' --include='*.yml' --include='*.md' . | grep -v '^./.git/' | grep -v 'formerly\|Formerly\|renamed\|pre-rename'"
check "compose has hy2 udp" grep -q 'HY2_PORT.*443/udp' docker-compose.yml
check "env documents modes" grep -q 'mlkem768-random' .env

check "install defaults interactive via tty" grep -q 'manage.sh" install </dev/tty' install.sh
check "success shows hy2 and subs" bash -c "grep -q 'Hysteria2 链接' manage.sh && grep -q 'SUB_DIR/urls.txt' manage.sh"
check "cert recreate forces rerender" grep -q 'up -d --force-recreate xray' manage.sh
check "sub refuses missing hy2" grep -q '不生成残缺订阅' manage.sh

check "hy2 link has mport hopping" grep -q 'mport=2800-3500' "$TMP/mlkem768-native/hy2-link.txt"
check "port series defined" grep -q 'PORT_SERIES="443,8443,9443,7443,10443,4443,5443,6443"' manage.sh
check "override writer exists" grep -q 'WRITE_PORT_OVERRIDE' manage.sh
check "cleanup workflow exists" test -f .github/workflows/cleanup.yml

check "host hop rule, no range publish" bash -c "grep -q SETUP_HOP_RULE manage.sh && ! grep -q 'HY2_HOP_RANGE.*udp' docker-compose.yml"
check "default install dir" grep -q '/opt/docker/EasyXray' install.sh

check "server.json 0600" test "$(stat -c %a "$TMP/mlkem768-native/server.json")" = "600"
check "hop range validation" bash -c "grep -q 'valid_hop_range' manage.sh"
check "ask_yes noninteractive refuses" bash -c "sed -n '/^ask_yes/,/^}/p' manage.sh | grep -A2 NONINTERACTIVE | grep -q 'return 1'"

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" = "0" ]
