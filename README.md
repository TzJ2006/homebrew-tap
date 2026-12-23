# Homebrew tap for macOS

## Desktop Video

[Desktop Video](https://github.com/TzJ2006/desktop-video-wallpaper-for-mac) plays dynamic wallpapers on macOS 14+ for Apple Silicon and Intel.

```sh
brew install --cask tzj2006/tap/desktop-video
open "/Applications/Desktop Video.app"
```

If Homebrew reports an untrusted tap, review the [cask](Casks/desktop-video.rb). If you trust it, run `brew trust --cask tzj2006/tap/desktop-video` and retry.

If you installed manually, quit Desktop Video and move the existing app out of Applications first. Homebrew checks the DMG against its pinned SHA-256. Version 6.0 is ad-hoc signed and has no Apple notarization. Review the [release](https://github.com/TzJ2006/desktop-video-wallpaper-for-mac/releases/tag/V6.0) before allowing it to open.

```sh
brew upgrade --cask desktop-video
brew uninstall --cask desktop-video
```

### Publishing Desktop Video

[Update Desktop Video](https://github.com/TzJ2006/homebrew-tap/actions/workflows/desktop-video.yml) checks the latest stable GitHub release hourly at minute 23 UTC. You can also choose **Run workflow** on main after publishing. Use tags such as `V6.1` or `V6.1.2` and upload `DesktopVideoV6-1.dmg` or `DesktopVideoV6-1-2.dmg` before publishing. The job compares the downloaded SHA-256 with GitHub’s asset digest and commits only the cask version and hash. It skips older versions and requires manual review if an existing version’s digest changes.

GitHub may disable scheduled workflows after 60 days of repository inactivity. Re-enable the workflow in Actions if needed.

## Amber

[Amber](https://github.com/TzJ2006/EyeCareAmber) schedules display warmth and dimming on macOS 15+ for Apple Silicon and Intel.

```sh
brew install --cask tzj2006/tap/eyecareamber
open /Applications/Amber.app
```

If Homebrew reports an untrusted tap, review the [cask](https://github.com/TzJ2006/homebrew-tap/blob/main/Casks/eyecareamber.rb). If you trust it, run `brew trust --cask tzj2006/tap/eyecareamber` and retry the installation.

If Amber is already installed manually, quit it and move the existing app out of Applications before installing. Homebrew verifies the release ZIP against its pinned SHA-256. The app is ad-hoc signed and has no Apple notarization. If macOS blocks it, review the release and use **System Settings → Privacy & Security → Open Anyway** only if you trust the download.

```sh
brew upgrade --cask eyecareamber
brew uninstall --cask eyecareamber
```

To update the cask, verify the universal ZIP against the published checksum and change both `version` and `sha256` in [the cask](Casks/eyecareamber.rb).
