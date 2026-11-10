#!/bin/bash
# 构建还原版插件并打包为（未签名）.s2plugin。
#
# 用法：bash build-plugin.sh [输出目录]
#
# 注意：
# - 产物未签名（signature.json 需要原发布者 Ed25519 私钥，无法伪造）。
#   加载需在 sub2api 开启 plugins.allow_unsigned（仅建议自建调试包）。
# - manifest.json 中的 files 哈希会按本次构建产物重新计算（原 manifest
#   里是官方二进制的哈希，仅作对照参考，仓库根目录保留原样副本）。
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:-dist}"
VERSION=$(python3 -c "import json;print(json.load(open('manifest.json'))['version'])")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/runtimes"
for target in darwin-arm64 linux-amd64 linux-arm64; do
    GOOS=${target%-*} GOARCH=${target#*-} CGO_ENABLED=0 \
        go build -trimpath -ldflags="-s -w" \
        -o "$STAGE/runtimes/$target/plugin" ./cmd/openai-ws-sse-accelerator
done
cp -r ui "$STAGE/"

python3 - "$STAGE" <<'EOF'
import json, hashlib, os, sys
stage = sys.argv[1]
m = json.load(open('manifest.json'))
files = {}
for root, _, names in os.walk(stage):
    for n in names:
        p = os.path.join(root, n)
        rel = os.path.relpath(p, stage)
        if rel == 'manifest.json':
            continue
        files[rel] = hashlib.sha256(open(p, 'rb').read()).hexdigest()
m['files'] = dict(sorted(files.items()))
json.dump(m, open(os.path.join(stage, 'manifest.json'), 'w'),
          ensure_ascii=False, indent=2)
EOF

mkdir -p "$OUT"
PKG="$OUT/openai-ws-sse-accelerator-v${VERSION}-unsigned.s2plugin"
(cd "$STAGE" && zip -qr - .) > "$PKG"
echo "构建完成: $PKG ($(du -h "$PKG" | cut -f1))"
echo "SHA256: $(shasum -a 256 "$PKG" | cut -d' ' -f1)"
