"""检查 Desktop Video 最新正式版，只更新对应的版本号和校验值。"""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import urllib.request

REPO = "TzJ2006/desktop-video-wallpaper-for-mac"
CASK = Path("Casks/desktop-video.rb")
VERSION = r"[0-9]+(?:\.[0-9]+){1,2}"


def update(cask, release):
    tag = release["tag_name"]
    print(f"Checking Desktop Video {tag}")
    if release["draft"] or release["prerelease"]:
        return cask
    if not re.fullmatch("V" + VERSION, tag):
        raise ValueError("Expected a stable tag like V6.1 or V6.1.2")
    version = tag[1:]
    current, = re.findall(rf'^  version "({VERSION})"$', cask, re.M)
    old_hash, = re.findall(r'^  sha256 "([a-f0-9]{64})"$', cask, re.M)
    if tuple(map(int, version.split("."))) < tuple(map(int, current.split("."))):
        print("Skipping older release")
        return cask

    # 只接受指定仓库和固定命名的安装包，同版本替换须人工复核。
    name = f"DesktopVideoV{version.replace('.', '-')}.dmg"
    url = f"https://github.com/{REPO}/releases/download/{tag}/{name}"
    assets = [a for a in release["assets"] if a["browser_download_url"] == url]
    if len(assets) != 1 or assets[0]["state"] != "uploaded":
        raise ValueError(f"Missing uploaded asset: {name}")
    digest = assets[0].get("digest")
    if current == version:
        if digest != "sha256:" + old_hash:
            raise ValueError("Same version has a different or missing digest")
        return cask

    # 流式校验下载内容，校验通过后才写入 Cask。
    print(f"Verifying {name}")
    with urllib.request.urlopen(url, timeout=60) as response:
        checksum = hashlib.file_digest(response, "sha256").hexdigest()
    if digest != "sha256:" + checksum:
        raise ValueError("Downloaded DMG does not match GitHub SHA-256")
    return cask.replace(f'  version "{current}"', f'  version "{version}"').replace(
        f'  sha256 "{old_hash}"', f'  sha256 "{checksum}"'
    )


if __name__ == "__main__":
    data = subprocess.check_output(["gh", "api", f"repos/{REPO}/releases/latest"])
    original = CASK.read_text()
    result = update(original, json.loads(data))
    if result != original:
        CASK.write_text(result)
