#!/usr/bin/env bash
# Builds signed apt and dnf repositories from the release .deb named in PKGBUILD.
# Usage: build.sh <output dir>. Signs with $GPG_KEY, or a throwaway key if empty.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
out=$(cd "$1" && pwd)
base=https://tzj2006.github.io/homebrew-tap
work=$(mktemp -d)
export GNUPGHOME=$work/gnupg
mkdir -m 700 "$GNUPGHOME"
trap 'gpgconf --kill gpg-agent; rm -rf "$work"' EXIT

# shellcheck source=/dev/null
source "$here/PKGBUILD"
curl -fsSL --retry 3 -o "$work/in.deb" "${source[0]}"
echo "${sha256sums[0]}  $work/in.deb" | sha256sum -c

if [ -n "${GPG_KEY:-}" ]; then
  gpg --batch --quiet --import <<<"$GPG_KEY"
else
  gpg --batch --quiet --passphrase '' --quick-gen-key 'throwaway test key' rsa4096 sign never
fi
key=$(gpg --list-secret-keys --with-colons | awk -F: '/^fpr/ {print $10; exit}')

# apt. Upstream depends on libappindicator3-1, which Debian 12+ no longer has.
root=$work/root
dpkg-deb -R "$work/in.deb" "$root"
cat > "$root/DEBIAN/control" <<EOF
Package: tokenmonitor
Version: $pkgver
Architecture: amd64
Maintainer: TzJ2006 <TzJ2006@users.noreply.github.com>
Installed-Size: $(du -sk "$root/usr" | cut -f1)
Section: utils
Priority: optional
Homepage: $url
Depends: libc6 (>= 2.39), libgtk-3-0t64 | libgtk-3-0, libwebkit2gtk-4.1-0, libayatana-appindicator3-1 | libappindicator3-1
Conflicts: token-monitor
Replaces: token-monitor
Description: $pkgdesc
EOF
mkdir -p "$out/deb" "$out/rpm"
dpkg-deb --root-owner-group -Zxz -b "$root" "$out/deb/tokenmonitor_${pkgver}_amd64.deb"
(
  cd "$out/deb"
  apt-ftparchive packages . > Packages
  gzip -kn Packages
  apt-ftparchive -o APT::FTPArchive::Release::Origin=TokenMonitor \
    -o APT::FTPArchive::Release::Architectures=amd64 release . > "$work/Release"
  mv "$work/Release" Release
  gpg --batch --local-user "$key" --clearsign -o InRelease Release
)

# dnf
rpmbuild -bb --quiet --target x86_64 --define "ver $pkgver" --define "stage $root" \
  --define "_topdir $work/rpm" "$here/tokenmonitor.spec"
cp "$work"/rpm/RPMS/x86_64/*.rpm "$out/rpm/"
rpmsign --define "_gpg_name $key" --addsign "$out"/rpm/*.rpm
createrepo_c --quiet "$out/rpm"
gpg --batch --local-user "$key" --armor --detach-sign "$out/rpm/repodata/repomd.xml"

gpg --armor --export "$key" > "$out/tokenmonitor.asc"
cat > "$out/tokenmonitor.sources" <<EOF
Types: deb
URIs: $base/deb/
Suites: ./
Architectures: amd64
Signed-By: /etc/apt/keyrings/tokenmonitor.asc
EOF
cat > "$out/tokenmonitor.repo" <<EOF
[tokenmonitor]
name=TokenMonitor
baseurl=$base/rpm/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=$base/tokenmonitor.asc
EOF
