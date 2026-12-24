# Changes

What is new in each version, newest first. Small changes raise the third number and larger features the second; the launch raises the first.

## 0.14.0 (not published yet)

- **Panel:** it is on from the start, so a tap of Mod opens it. If you never touched its switch, it comes on with the update, and so does showing notifications in the corner, unless another program already does. The same happens if you had turned it on and off again: Pole kept no note of that until now. Turn it off in Settings, Panel, and it stays off. The island and the shelf are still off from the start.
- **Look:** the light of the tiles is now in menus, lists of choices, dialogs, window previews, the launcher in one piece, the clipboard, the screenshot bar and the cards of settings. In light and high contrast they stay flat.
- **Calendar:** two tiles, the month and the day you picked.
- **Power:** four tiles. Lock and Sleep act on a click; Restart and Shut down still ask you to hold.
- **Background apps:** two tiles, with dragging between them as before.
- **Dock and corner:** they stay black. A switch in Settings, Shelf, gives them the light too.
- **Shelf that floats:** a switch in Settings, Shelf, keeps the minimap, the dock and the corner off the edge of the screen, whatever the island does. Off from the start.
- **Fixed:** with the island off and the panel on, settings said reminders, the rain warning and how long a notification stays had no effect. They do.
- **Fixed:** the line around a dialog follows the theme, so it is clear in high contrast.

## 0.13.0 (2026-12-24)

It brings 0.12.0 with it, which was not published on its own.

- **Look:** the panels, the launcher in tiles and the cards share one surface, with a soft light from its corner. In the light theme the shadows are short and soft. What there is to read is at least 13 px.
- **Quick settings:** a column of tiles, with your name on top. Only the circle of what is on lights up, and the circle is what switches it.
- **Notifications:** a tile for each app and day, with the app's icon and the message first.
- **Corner of the shelf:** apps, status and time in three groups, with the date beside the time. The volume's icon shows when it is low or muted.
- **Island:** a large clock beside what comes next, and the cover of what plays fills it.
- **Settings:** each theme is shown on its own ground. A row explains itself only where that prevents a mistake, and what depends on another goes under it.
- **Password dialog:** it says who asks, and Details shows the program. It opens by itself when the program is not one of the system's.
- **Empty lists:** they say so in larger letters.

## 0.12.0 (published with 0.13.0)

- **Movement:** the panel opens from a line into its tiles, the same tiles become the launcher as you type, and all of it closes into what you chose. The wallpaper steps back meanwhile. Reduced motion turns it off.
- **Theme:** a new theme opens in a circle from the button you pressed. By the hour, over a game and on the lock it changes at once.
- **Wallpaper:** a new one comes in three parts, one after the other.
- **Launcher:** results glide to their new place as you type, instead of being drawn again.
- **Notifications in the corner:** each comes from the edge of the screen, up to three at once, with the volume under them. A critical one stays until you dismiss it.
- **Sounds:** short ones for notifications, the volume, a screenshot, the lock, a device and the panel, in three styles. On from the start, and silent in a game, while recording and in Quiet. Settings, Sound has the switch, the style and how loud.
- **Memory:** Pole gives back what it no longer uses, and with the island and the shelf off it keeps less.

## 0.11.0 (2026-12-23)

- **Panel:** a tap of Mod opens it in the middle of the screen, and another closes it. Time, music, notifications, volume, network, Bluetooth, Quiet and night light, in one of three layouts: Mosaic, Wide cover or Today. Start typing and the launcher takes over; delete it all and the panel is back. Off until you turn it on in Settings, Panel.
- **Notifications without the island:** with the panel on and the island off, notifications, volume, brightness, battery, reminders and rain show on a card in the bottom right corner. Over a game only what is critical, and the volume you change.
- **Quiet:** a button of the panel. Only critical notifications show, and the others wait in the list.
- **Launcher and clipboard:** a second look, in separate tiles like the panel. Pick it in Settings, Launcher & clipboard.
- **Volume:** the whole last third of the bar is yellow, from 67.
- **Fixed:** a large copied picture stopped the clipboard from keeping what came after it, and holding Enter to shut down could start over by itself.

## 0.10.0 (2026-12-23)

The first one published since the beta: everything below, from 0.1.0 on, comes with it.

- **Island:** the clock is always there, floating or hanging, and not only with the pointer near.
- **Shelf:** the minimap, the dock and the corner have the same height, 45 px.
- **Notifications:** an open group folds again with "Show less". What you dismiss is torn off, and Clear all takes the whole list in one pull.
- **Volume:** past 70 the bar turns yellow.
- **Clipboard:** it can keep what you copied until you clear it, on the disk and readable only by you.
- **Settings:** changes left on another page wait above About, with Discard and Save. The previews of the island and the shelf show each change as it happens.
- **Calendar:** the week starts on Sunday, unless you pick Monday.
- **Power:** standby can wait up to 30 minutes, and never comes later than the lock.
- **Fixed:** the volume bar was missing when Sound was the first page opened, and Esc did not close the notifications after Clear all from the keyboard.

## 0.9.0

- **Settings, the preview:** it may stand beside the settings instead of on top. Pick it in About, under "Where the preview goes"; it changes at once.
- **Network:** each network around has its signal, and a button that connects. One you know can be forgotten from there.
- **Night light:** it is on the page of the screens, with its warmth and its hours, and no longer a tab of Appearance. `pole call settings open "night light"` still opens it.
- **Screens:** a refresh rate reads as people know it, such as 144 Hz.

## 0.8.0

- **Hardware:** About shows what the computer is made of and how busy it is: processor, graphics, memory, disks, motherboard and screens.
- **Settings of Niri:** displays, windows, keyboard and keybinds no longer give you lines to copy. What you pick is saved with the rest, and each page says that Niri does not use it yet.
- **First run:** the step with the keys is gone. The launcher still needs a key of its own, as in the [installation guide](INSTALLATION.md#shortcuts).
- **Night light:** also on the page of the screens.

## 0.7.1

- **Fixed:** in the settings menu, the name of a page is whole at every text size.

## 0.7.0

Everything here is off, or as it was, until you turn it on.

- **Wallpaper:** it can change by itself, by name or in any order, fill the screen or show whole, and wipe from one to the next. A screen can have an image of its own, and so can the lock.
- **Appearance:** the light theme between two hours, a night light, and larger text in the launcher, the panels and the settings.
- **Power:** the screen can dim and the computer suspend after some minutes, power saver can come on with little battery, and a battery that knows how can stop charging early.
- **Weather:** the temperature of a city and a warning before rain, from Open-Meteo. Only the coordinates of the city leave the computer, and only while it is on.
- **Calendar:** a reminder 5, 10 or 30 minutes before an event. New calendar folders are read at once.
- **Notifications:** they can go after 1, 7 or 30 days, and the lock can say what the last one says.
- **Sound:** how loud each app is, while it plays.

## 0.6.0

- **Settings, redesigned:** a sidebar with your profile, icons and the current state of each page, tabs inside the larger pages, cards in two columns, and save under the preview.

## 0.5.0

- **Off by default:** Pole starts as a launcher and nothing else. The island and the shelf (minimap, dock and corner) each have a switch in settings, and bring everything they had. This is also so when you update: a `settings.json` you already have keeps your choices, but both start off.
- **Launcher:** without the island and the shelf it opens in the middle of the screen, from a line, and so does the clipboard. It now finds settings, screenshot, recording, clipboard, quick settings and lock.
- **Notifications:** while the island is off Pole does not take them, so another program can.
- **First run:** it no longer opens by itself. `pole call welcome open` still does it.

## 0.4.1

- **Text:** everything is written in sentence case, with acronyms and keys as usual (CPU, Wi-Fi, Esc). Names of apps, networks, files and tracks stay as they come.
- **Settings:** the lock has a switch to follow the theme, and night is in the list of themes.
- **Fixed:** the banners keep their colours in the light theme.

## 0.4.0

- **Theme:** the whole shell follows it. The island, the shelf, the launcher, the panels, the first run and game mode change with the windows of pole.
- **Settings:** the banners show the shell in a theme before you save it.
- **Lock:** it stays dark, unless `lockFollowsTheme` is on in `settings.json`. The login is always dark.

## 0.3.0

- **Settings:** new pages for wallpaper, launcher & clipboard, clock & calendar, capture and windows, and more options for the island, the shelf and sound.
- **Between computers:** settings can be copied and pasted.
- **Fixed:** unsaved changes survive a live reload.

## 0.2.0

- **Settings show before they save:** a change is seen first in the page's banner, and applies when you save it, with the button or ctrl+s. Discard takes it back.
- **Pages:** the island and what is at the bottom of the screen have a page each.
- **Banners:** the page's name is gone where there is something better to show.
- **Fixed:** the first run's card lost its steps when Pole reloaded under it.

## 0.1.0

- **First run:** a card that comes out of the island, to pick its shape, copy the keys for Niri and pick the theme. `pole call welcome open` brings it back.
- **Settings:** a window with every choice, eighteen pages and a search, each page with its own banner.
- **Profiles:** work, night and game change what you pick, by hand or by themselves.
- **Privacy:** while the screen is shared or recorded, Pole hides notification text, events, music and network names, and a ring beside the island says so.
- **Panels:** quick settings, notifications, calendar and power, opened from the pill at the bottom right.
- **Dialogs:** the password for an administrator, Bluetooth pairing, and what an app may see of the screen.
- **Login:** Pole's own, on greetd. Off by default.
- **Lock:** the wallpaper out of focus behind it, and the whole screen goes into the island when it opens.
- **Games:** frames a second, the processor's temperature and the time on the island.
- **Launcher:** files show sooner.
- **Fixed:** what depends on running on battery never came on.
- **Gone:** the home-manager module.

## 0.0.1-beta (2026-12-22)

- The first version: the island, the pills with the minimap, the launcher, the clipboard, screenshots and recording, the lock, and the wallpaper.
