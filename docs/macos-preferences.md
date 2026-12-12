# macOS preferences

This checklist records the repository author's optional settings. For installation, start with the [README](../README.md#set-up-a-machine).

The [system settings script](../home/.chezmoiscripts/run_onchange_after_00-system-settings.sh.tmpl) can set JPG screenshots, show hidden files and the path and status bars in Finder, speed up Dock auto-hide, and change a few Finder, Preview, and TextEdit defaults. It restarts Finder, Dock, and TextEdit to load its changes. Review the script when deciding whether to run it during setup.

## First-time setup

- Use a short local username and a descriptive Mac name, such as `john-personal-mbp`. Set the display name under **General → About**, and the local hostname under **General → Sharing**. Review which sharing services you need.
- Review macOS and App Store updates. If an Intel-only app requires Rosetta on Apple silicon, follow the prompt when opening the app.
- Sign in to your Apple Account if needed. Review iCloud sync, Find My, Touch ID, FileVault, and Apple Pay in System Settings.

## System Settings

| Area | Preferred settings |
| --- | --- |
| Wi-Fi | Turn off prompts to join hotspots. |
| Updates and passwords | Review automatic update options. Disable Apple password autofill when using another password manager. |
| Appearance | Switch appearance automatically and always show scroll bars. Turn off True Tone. |
| Accessibility | Set mouse and trackpad scroll speed to 6/7 in Pointer Control. |
| Siri and Spotlight | Turn off Apple Intelligence, Siri, Spotlight search feedback, and related analytics. Hide Spotlight in the menu bar. |
| Menu bar | Show battery percentage. |
| Desktop and Dock | Keep a small, mostly empty Dock. Use Scale Effect, minimize windows into the app icon, enable auto-hide, and hide suggested and recent apps. Disable the window title bar double-click action. |
| Desktop and windows | Hide desktop items, show the desktop on wallpaper click only in Stage Manager, and disable window tiling by dragging. |
| Mission Control | Keep Spaces in a fixed order. Turn off drag-to-top Mission Control and disable Hot Corners. |
| Notifications and sound | Keep only useful app notifications. Turn off the startup sound. |
| Lock Screen | Start the screen saver after 5 minutes. Turn the display off after 5 minutes on battery or 10 minutes on power. Show the clock on the screen saver and Lock Screen. |
| Keyboard | Set the fastest repeat rate and shortest repeat delay. Disable the Globe key action and unused Mission Control and Spotlight shortcuts. Add French Numerical input. Turn off automatic corrections, capitalization, inline predictions, double-space period, and smart quotes and dashes. |
| Trackpad | Set tracking to 7/9, light click, tap to click, and natural scrolling. Turn off Force Click, lookup, and smart zoom. |
| Mouse | Set scroll speed near 4/9, enable natural scrolling, and turn off pointer acceleration. |
| Apple services | Review which services use Location Services. Sign out of Game Center if unused. |

## Finder

- Set your preferred view in Finder. Open **View → Show View Options**, select **Always open in** that view, and choose **Use as Defaults**.
- Open new windows at the home folder and hide desktop icons and unused tags.
- Keep Recents, Desktop, Documents, Downloads, the home folder, and `Dev` in the sidebar. Hide unused iCloud and computer locations.
- Show filename extensions, keep folders at the top, and search the current folder by default. Turn on the preview pane if useful.

## Apps

The [Brewfile](../home/Brewfile.tmpl) lists the apps managed by Homebrew. Use the settings below for apps you choose to use.

| App | Preferred settings |
| --- | --- |
| Apple Mail | Add accounts, count unread mail across all mailboxes, and show recent messages first. |
| Contacts and Calendar | Sort contacts by first name and use the French address format. Set the preferred default calendar and set alerts to 15 minutes for events and one day for all-day events. |
| Find My, Messages, and Notes | Check Find My devices and message forwarding. Review iCloud sync for Messages and Contacts. Start new notes with body text and turn off date grouping. |
| Logitech Options+ | Map the wheel button to middle click and the top button to wheel mode. Use the thumb wheel for horizontal scroll and the gesture button for window navigation. Set the pointer to 65%, main scroll to 50% with SmartShift and standard direction, and the thumb wheel to 75% with inverted direction. |
| SwipeAeroSpace | Use three fingers with a 0.15 threshold. Enable natural swipes, skip empty workspaces, disable wrapping, and launch at login. |
| Ice | Launch at login. Use the Chevron icon, Smart re-hiding, and the split rounded menu bar with a solid Magnesium tint. Keep the Ice Bar, hover/scroll reveal, and section dividers off. Show all items when Command-dragging. Check for updates automatically and download them manually. |
| Mos | Check the imported mouse preferences. |
| Bitwarden | Lock on system lock. Enable PIN or Touch ID unlock and approve browser integration requests. For SSH, follow the [Bitwarden setup](../README.md#bitwarden-with-ssh-signing). |
| Brave and Chrome | Join your browser sync setup if you use one. |
| Cursor | Sign in and disable Settings Sync for settings and keybindings when managing them with chezmoi. |
| ChatGPT | Sign in, hide the menu bar icon, and turn off Work with Apps. Set speech to French with the Spruce voice. |
| Notion and Todoist | Sign in and hide their menu bar icons. Review Notion's analytics and marketing cookie settings. Use French and sync the theme in Todoist. |
| Raindrop and Google Drive | Sign in and review what you want to sync. |
| Spotify | Use Very High quality for streaming and downloads, enable automatic quality adjustment, and turn off looping visuals and launch at login. |
| Screaming Frog SEO Spider | Choose a database folder. |

The Akko Cloud Driver is a separate install for an Akko keyboard.

## Browser extensions

- **Passwords and browsing.** Bitwarden, Dark Reader, Raindrop.io, Todoist, and uBlock Origin or uBlock Origin Lite.
- **Development and accessibility.** CSS Peeper, GoFullPage, JSON Formatter, Localhost Open Graph Tester, React Developer Tools, Wappalyzer, WAVE, and WhatFont.
- **SEO and analytics.** Detailed SEO and Tag Assistant.
- **Optional wallets.** MetaMask or Rabby Wallet.
