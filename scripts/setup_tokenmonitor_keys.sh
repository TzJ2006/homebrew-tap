#!/usr/bin/env bash
# Run once by the tap owner: creates the apt/dnf signing key and the AUR SSH key,
# and stores both as Actions secrets. Private copies stay in <key dir>; back them up.
# Usage: setup_tokenmonitor_keys.sh <new key dir>
set -euo pipefail
umask 077
mkdir "$1"
cd "$1"
repo=TzJ2006/homebrew-tap

GNUPGHOME=$(mktemp -d)
export GNUPGHOME
trap 'gpgconf --kill gpg-agent; rm -rf "$GNUPGHOME"' EXIT
gpg --batch --passphrase '' --quick-gen-key 'TokenMonitor packages <TzJ2006@users.noreply.github.com>' rsa4096 sign never
gpg --batch --armor --export-secret-keys > linux-repo-private.asc
ssh-keygen -q -t ed25519 -N '' -C tokenmonitor-aur -f aur

gh secret set LINUX_REPO_GPG_KEY -R "$repo" < linux-repo-private.asc
gh secret set AUR_SSH_KEY -R "$repo" < aur
echo "Keys saved in $PWD. Add this public key to your AUR account:"
cat aur.pub
