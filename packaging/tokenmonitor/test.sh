#!/usr/bin/env bash
# Installs from the repositories in <site dir> inside clean containers, and writes
# the AUR files (PKGBUILD, .SRCINFO) to <aur dir>. Usage: test.sh <site dir> <aur dir>
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$2"
site=$(cd "$1" && pwd) aur=$(cd "$2" && pwd)
base=https://tzj2006.github.io/homebrew-tap local=http://localhost:8123
cp "$here/PKGBUILD" "$aur/"
chmod 777 "$aur"

python3 -m http.server 8123 -d "$site" >/dev/null 2>&1 &
server=$!
logs=$(mktemp -d)
trap 'kill $server; rm -rf "$logs"' EXIT

# Every linked library must resolve, and the tray library must be installed.
check='! ldd /usr/bin/token-monitor | grep "not found" && ldconfig -p | grep -q appindicator3'
apt="set -e; export DEBIAN_FRONTEND=noninteractive; apt-get update -q; apt-get install -qy curl
  mkdir -p /etc/apt/keyrings
  curl -fsSo /etc/apt/keyrings/tokenmonitor.asc $local/tokenmonitor.asc
  curl -fsS $local/tokenmonitor.sources | sed 's|$base|$local|' > /etc/apt/sources.list.d/tokenmonitor.sources
  apt-get update -q; apt-get install -qy tokenmonitor; $check"
dnf="set -e
  curl -fsS $local/tokenmonitor.repo | sed 's|$base|$local|' > /etc/yum.repos.d/tokenmonitor.repo
  dnf install -qy tokenmonitor; $check"
arch="set -e; pacman -Syu --noconfirm --needed base-devel >/dev/null
  useradd -m build; echo 'build ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/build
  cp /aur/PKGBUILD /home/build/; chown build /home/build/PKGBUILD
  su build -c 'cd && makepkg --printsrcinfo > .SRCINFO && makepkg -si --noconfirm'
  cp /home/build/.SRCINFO /aur/; $check"

declare -A pids
run() { # <image> <script> [docker args]
  local image=$1 script=$2; shift 2
  timeout 900 docker run --rm --network host "$@" "$image" bash -c "$script" > "$logs/${image//[:\/]/_}" 2>&1 &
  pids[$image]=$!
}
run ubuntu:24.04 "$apt"
run debian:13 "$apt"
run fedora:latest "$dnf"
run archlinux:latest "$arch" -v "$aur:/aur"

failed=0
for image in "${!pids[@]}"; do
  if wait "${pids[$image]}"; then
    echo "ok      $image"
  else
    echo "FAILED  $image"; tail -40 "$logs/${image//[:\/]/_}"; failed=1
  fi
done
exit $failed
