# Homebrew tap for Amber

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
