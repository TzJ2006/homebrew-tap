"""检查 TokenMonitor 最新正式版，更新 Cask 和 PKGBUILD 的版本号与校验值。"""
import json
from pathlib import Path
import re
import subprocess

REPO = "Michael-OvO/TokenMonitor"
CASK = Path("Casks/tokenmonitor.rb")
PKGBUILD = Path("packaging/tokenmonitor/PKGBUILD")
VERSION = r"[0-9]+\.[0-9]+\.[0-9]+"
HASH = r"[a-f0-9]{64}"


def digest(release, name):
    found = [a for a in release["assets"] if a["name"] == name and a["state"] == "uploaded"]
    if len(found) != 1:
        raise ValueError(f"Missing uploaded asset: {name}")
    match = re.fullmatch(f"sha256:({HASH})", found[0].get("digest") or "")
    if not match:
        raise ValueError(f"Missing SHA-256 digest: {name}")
    return match[1]


def replace(text, pattern, value):
    text, count = re.subn(pattern, lambda m: m[1] + value + m[2], text, flags=re.M)
    if count != 1:
        raise ValueError(f"Expected one match for {pattern}")
    return text


def update(cask, pkgbuild, release):
    tag = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch("v" + VERSION, tag):
        raise ValueError(f"Expected a stable tag like v1.2.3, got {tag}")
    version = tag[1:]
    current, = re.findall(rf'^  version "({VERSION})"$', cask, re.M)
    if tuple(map(int, version.split("."))) < tuple(map(int, current.split("."))):
        print("Skipping older release")
        return cask, pkgbuild
    dmg = digest(release, f"TokenMonitor_{version}_aarch64.dmg")
    deb = digest(release, f"TokenMonitor_{version}_amd64.deb")
    if version == current and (dmg not in cask or deb not in pkgbuild):
        # 同版本的安装包被替换，须人工复核。
        raise ValueError(f"Assets of {tag} changed after they were published here")
    cask = replace(cask, rf'^(  version "){VERSION}(")$', version)
    cask = replace(cask, rf'^(  sha256 "){HASH}(")$', dmg)
    pkgbuild = replace(pkgbuild, rf"^(pkgver=){VERSION}()$", version)
    pkgbuild = replace(pkgbuild, rf"^(sha256sums=\('){HASH}('\))$", deb)
    return cask, pkgbuild


if __name__ == "__main__":
    data = subprocess.check_output(["gh", "api", f"repos/{REPO}/releases/latest"])
    old = CASK.read_text(encoding="utf-8"), PKGBUILD.read_text(encoding="utf-8")
    new = update(*old, json.loads(data))
    if new != old:
        CASK.write_text(new[0], encoding="utf-8", newline="\n")
        PKGBUILD.write_text(new[1], encoding="utf-8", newline="\n")
