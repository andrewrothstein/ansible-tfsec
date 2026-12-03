#!/usr/bin/env sh
set -e
MIRROR=https://github.com/aquasecurity/tfsec/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local lchecksums="$2"
    local os="$3"
    local arch="$4"
    local dotexe="${5:-}"
    local platform="$os-$arch"
    local file="tfsec-${platform}${dotexe}"
    local url="$MIRROR/v${ver}/$file"
    local sum
    sum=$(awk -v f="$file" '$2 == f { print $1 }' "$lchecksums")
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for $file in $MIRROR/v${ver}/tfsec_checksums.txt" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dlver () {
    local ver="$1"
    local lchecksums="$DIR/tfsec_${ver}_checksums.txt"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$MIRROR/v${ver}/tfsec_checksums.txt"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lchecksums" darwin amd64
    dl "$ver" "$lchecksums" darwin arm64
    dl "$ver" "$lchecksums" linux amd64
    dl "$ver" "$lchecksums" linux arm64
    dl "$ver" "$lchecksums" windows amd64 .exe
    dl "$ver" "$lchecksums" windows arm64 .exe
}

for v in "${@:-1.28.14}"; do
    dlver "$v"
done
