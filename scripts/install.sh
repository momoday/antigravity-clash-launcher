#!/bin/sh
set -eu
fail() { echo "$*" >&2; exit 1; }
case "$#:${1:-}" in 0:|1:--check) ;; *) fail "用法: sh scripts/install.sh [--check]" ;; esac
[ "$(uname -s)" = Darwin ] || fail "需要 macOS。"
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target=${ANTIGRAVITY_APP:-/Applications/Antigravity.app}
if [ -z "${ANTIGRAVITY_APP:-}" ] && [ ! -d "$target" ]; then target="$HOME/Applications/Antigravity.app"; fi
[ "$(/usr/bin/plutil -extract CFBundleIdentifier raw "$target/Contents/Info.plist" 2>/dev/null)" = com.google.antigravity ] || fail "找不到 Google Antigravity 桌面版，或应用位置有误。"
port=${CLASH_PORT:-}
if [ -z "$port" ]; then
    cfg="$HOME/Library/Application Support/io.github.clash-verge-rev.clash-verge-rev/clash-verge.yaml"
    [ -r "$cfg" ] || fail "无法读取 Clash 配置，请通过 CLASH_PORT 指定混合端口。"
    port=$(awk '/^mixed-port:[[:space:]]/ {print $2; exit}' "$cfg")
fi
case "$port" in ''|*[!0-9]*) fail "Clash 端口必须是数字。" ;; esac
[ "$port" -ge 1 ] && [ "$port" -le 65535 ] || fail "端口超出范围。"
proxy="http://127.0.0.1:$port"
result=$(/usr/bin/curl -q --noproxy '' --proxy "$proxy" -sS -o /dev/null --max-time 12 -w '%{http_connect}/%{http_code}' https://www.google.com/generate_204) || fail "Clash 连接失败，请检查端口及节点。"
[ "$result" = 200/204 ] || fail "代理检测返回 $result，预期 200/204。"
echo "代理检测成功：$proxy"
[ "${1:-}" != --check ] || exit 0

dest=${INSTALL_DIR:-"$HOME/Applications"}
mkdir -p "$dest"
app="$dest/Antigravity 代理版.app"
[ ! -e "$app" ] && [ ! -L "$app" ] || fail "已存在：$app。已保留原文件。"
tmp=$(mktemp -d "$dest/.antigravity-build.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
contents="$tmp/launcher.app/Contents"
mkdir -p "$contents/MacOS"
cp "$src/Info.plist" "$contents/Info.plist"
/usr/bin/plutil -insert ClashPort -integer "$port" "$contents/Info.plist"
/usr/bin/plutil -insert TargetApp -string "$target" "$contents/Info.plist"
/usr/bin/xcrun swiftc -module-cache-path "$tmp/modules" "$src/Launcher.swift" -o "$contents/MacOS/launcher"
/usr/bin/codesign --force --sign - "$tmp/launcher.app"
/usr/bin/codesign --verify --strict "$tmp/launcher.app"
/bin/mv -nh "$tmp/launcher.app" "$app"
[ ! -e "$tmp/launcher.app" ] || fail "目标位置已被占用。"
echo "已安装：$app"
