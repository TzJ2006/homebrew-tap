# Repackages the binary from the release .deb; needs --define "ver X" and "stage DIR".
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none

Name:      tokenmonitor
Version:   %{ver}
Release:   1
Summary:   Tray app that tracks AI coding token usage, cost and rate limits
License:   GPL-3.0-only
URL:       https://github.com/Michael-OvO/TokenMonitor
# The tray library is opened at run time, so rpm cannot detect it.
Requires:  (libayatana-appindicator-gtk3 or libappindicator-gtk3)
Conflicts: token-monitor

%description
TokenMonitor reads local session logs and shows token usage, cost and rate
limits for Claude Code, Codex CLI, Cursor, Gemini CLI, Kimi Code and Antigravity.

%install
mkdir -p %{buildroot}
cp -a %{stage}/usr %{buildroot}/

%files
%defattr(-,root,root)
/usr/bin/token-monitor
/usr/share/applications/TokenMonitor.desktop
/usr/share/icons/hicolor/*/apps/token-monitor.png
