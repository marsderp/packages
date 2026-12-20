# Nidi

Chat, mail and AI services in one window. Each service runs in its own space with its own login, so you can keep several accounts of the same service side by side. Nidi is built to use little memory: services you don't use can sleep or close until you open them again.

- Any web service, or a custom website by URL.
- Workspaces group services. Switch from the sidebar or with a shortcut.
- Per-service settings: notifications, unread badges, mute, how links open, microphone, camera and screen sharing.
- Unread counts on the tray icon, the Dock and the Windows taskbar.
- Remembers its window size, position and monitor.
- Updates itself. When a new version is out, an arrow button appears in the sidebar.

## Install

| Platform | How |
| --- | --- |
| Windows 10 and 11 | Scoop: see the [bucket's guide](https://github.com/marsderp/scoop-bucket#nidi) |
| macOS 14 or later | Homebrew: `brew install --cask marsderp/tap/nidi` ([tap's guide](https://github.com/marsderp/homebrew-tap)) |
| Linux (Ubuntu 22.04+, Debian 12+, Fedora 41+) | The `.deb` or `.rpm` from the [latest release](https://github.com/marsderp/packages/releases?q=nidi&expanded=true) |

The builds are not signed with an Apple or Microsoft certificate yet. Installs through Homebrew and Scoop normally show no warning; a file downloaded in a browser may.

## Screenshots

The images follow your GitHub theme, light or dark. The services shown are not signed in.

### Windows

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/windows-main-dark.png">
  <img src="screenshots/windows-main-light.png" alt="Nidi on Windows: main window with the service sidebar" width="800">
</picture>

Services in one window, each with its own login.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/windows-workspaces-dark.png">
  <img src="screenshots/windows-workspaces-light.png" alt="Nidi on Windows: workspace list open beside the sidebar" width="800">
</picture>

Workspaces group services.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/windows-settings-dark.png">
  <img src="screenshots/windows-settings-light.png" alt="Nidi on Windows: Services tab in Settings" width="800">
</picture>

Settings lists every service with its workspace and whether it stays live or sleeps.

### macOS

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/macos-main-dark.png">
  <img src="screenshots/macos-main-light.png" alt="Nidi on macOS: main window with the service sidebar" width="800">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/macos-workspaces-dark.png">
  <img src="screenshots/macos-workspaces-light.png" alt="Nidi on macOS: workspace list open beside the sidebar" width="800">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/macos-settings-dark.png">
  <img src="screenshots/macos-settings-light.png" alt="Nidi on macOS: Services tab in Settings" width="800">
</picture>
