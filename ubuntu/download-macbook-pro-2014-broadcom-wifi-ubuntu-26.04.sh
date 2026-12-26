#!/bin/bash
# ========================================
# Script to Download the Broadcom WiFi Driver Packages for a MacBook Pro 2014 running Ubuntu 26.04
# Run it on any macOS or Linux machine with internet. It downloads the driver and its build tools from the Ubuntu servers, and packs them into macbook-pro-2014-broadcom-wifi-ubuntu-26.04.tar.gz next to this script.
# Then copy that archive to the home directory of the MacBook and run install-macbook-pro-2014-broadcom-wifi-ubuntu-26.04.sh there.
#
# The archive is in .gitignore on purpose: the Broadcom driver and the GPL packages have their own redistribution terms.
# ========================================

source "$(dirname "$0")/../utils.sh"
cd "$(dirname "$0")"

MIRROR="http://archive.ubuntu.com/ubuntu"
ARCHIVE="$PWD/macbook-pro-2014-broadcom-wifi-ubuntu-26.04.tar.gz"

if [ -e "$ARCHIVE" ]; then
  print_ok "$(basename "$ARCHIVE") already exists, skipping. Delete it first to download it again."
  exit 0
fi

# macOS has shasum, Linux has sha256sum.
if command -v sha256sum &>/dev/null; then
  SHA256=(sha256sum)
else
  SHA256=(shasum -a 256)
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
mkdir "$WORK_DIR/wifi-debs"

print_step "Downloading the driver packages from $MIRROR..."
# The versions are fixed to the ones in the Ubuntu 26.04 release, because they must match the packages already on a fresh install.
# The mirror has no HTTPS, so the checksums are what proves that each file is the original.
while read -r checksum path; do
  file="$WORK_DIR/wifi-debs/$(basename "$path")"
  print_info "$(basename "$path")"
  curl -fsSL --retry 3 "$MIRROR/$path" -o "$file"
  if [ "$("${SHA256[@]}" "$file" | cut -d ' ' -f 1)" != "$checksum" ]; then
    print_error "Wrong checksum for $(basename "$path"). No archive was created."
    exit 1
  fi
done <<'EOF'
5a9ca3537df630eed1cfd99cf46e04ec8b18b165c86d8103c503857c13378794  pool/restricted/b/broadcom-sta/broadcom-sta-dkms_6.30.223.271-29ubuntu1_amd64.deb
763fa3325cb0cb5dff197ddfce2671da824c8af9ddb98a585c1fad0419870124  pool/main/b/bzip2/bzip2_1.0.8-6build2_amd64.deb
ee54ecfaa27b77207b27a5836670f14fe00161059eb07a0de6d4a73669480f61  pool/main/d/dkms/dkms_3.2.2-1ubuntu1_all.deb
507b526fd78f9dff89696bbc3085af3117059f37fd281542778ac8b97be44690  pool/main/d/dpkg/dpkg-dev_1.23.7ubuntu1_all.deb
df0e5375c9e981b18e396c2e9ec1e359f226576a9b94a311bf07603f3ca6023a  pool/main/g/gcc-15/gcc-15-x86-64-linux-gnu_15.2.0-16ubuntu1_amd64.deb
28da225c111d3ce9d230209cca24db46ec645f631f593f188bef718d8a1e4711  pool/main/g/gcc-15/gcc-15_15.2.0-16ubuntu1_amd64.deb
7393f33be5584941bcfbd03a25901058c708046ee5dded01c21d56652a2d0eb7  pool/main/g/gcc-defaults/gcc-x86-64-linux-gnu_15.2.0-5ubuntu1_amd64.deb
d780844418b745c432a5d6c85f055625f37e27523b026baee0c87d386a0aab0a  pool/main/g/gcc-defaults/gcc_15.2.0-5ubuntu1_amd64.deb
d59b3a851c0b58759e9f940fa407f68a6ef46401381e5389c74e5ded5419262d  pool/main/g/gcc-16/libasan8_16-20260322-1ubuntu1_amd64.deb
484ac5fd30a19bfade8db336fe70f3c046beccd1c9a9ac327fcd89d29dd5a125  pool/main/g/gcc-16/libcc1-0_16-20260322-1ubuntu1_amd64.deb
984ca70b4b4af43812abeb6aa890ed0e8b7a725c9ac193b00d4df470fca1c1fe  pool/main/d/dpkg/libdpkg-perl_1.23.7ubuntu1_all.deb
32fa5bde1891f46fd4f422e466c863fb78e834b634e1aa08211c8eea68870af5  pool/main/g/gcc-15/libgcc-15-dev_15.2.0-16ubuntu1_amd64.deb
6bd25c936289463c6472290d3b4377edf8dd4f5e3a07f356fb0adf2de04a8055  pool/main/g/gcc-16/libhwasan0_16-20260322-1ubuntu1_amd64.deb
ef841c269b5e9f324e38b1069f712a13c29237051f037847d1de79441dc3a9a2  pool/main/g/gcc-16/libitm1_16-20260322-1ubuntu1_amd64.deb
c90895d3b6cd164fcb54def68c7dff74419f869c837fa607e3f54c1a0e742263  pool/main/g/gcc-16/liblsan0_16-20260322-1ubuntu1_amd64.deb
420e777fef436f397a85ddedde53fbb44f92c7ca8e87d581f9d86573859e1aa4  pool/main/g/gcc-16/libquadmath0_16-20260322-1ubuntu1_amd64.deb
95b7a9b63096840cb960562d190a802a541055366eb4bc756c763d7de6e174d8  pool/main/g/gcc-16/libtsan2_16-20260322-1ubuntu1_amd64.deb
cde09806b1b60d0ab8ab96033177cb21a0290333a946f25572de8f72b4403695  pool/main/g/gcc-16/libubsan1_16-20260322-1ubuntu1_amd64.deb
4201421a400172721d7e8f39db7f4ae1b65fe06f6ed8151b3346a2809871583b  pool/main/l/lto-disabled-list/lto-disabled-list_79_all.deb
a86f39d57a32b7c919c0ad721fc2f17ab533a42fda348c8d81a4eea1577a014f  pool/main/m/make-dfsg/make_4.4.1-3_amd64.deb
EOF

print_step "Creating the archive..."
# COPYFILE_DISABLE stops macOS tar from adding its own metadata files to the archive.
COPYFILE_DISABLE=1 tar -czf "$WORK_DIR/wifi.tar.gz" -C "$WORK_DIR" wifi-debs
mv "$WORK_DIR/wifi.tar.gz" "$ARCHIVE"
print_ok "Created $ARCHIVE"
