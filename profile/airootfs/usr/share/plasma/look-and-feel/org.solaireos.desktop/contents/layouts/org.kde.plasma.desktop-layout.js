// SolaireOS default desktop layout (Plasma 6 scripting API).
// Runs the first time a user logs in.

// ---------- Top menu bar ----------
var bar = new Panel;
bar.location = "top";
bar.height = Math.round(gridUnit * 1.6);
bar.floating = false;

var menu = bar.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "/usr/share/solaire/icons/solaire-logo.svg");

bar.addWidget("org.kde.plasma.appmenu");          // the focused app's own menus (File, Edit, View...)
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.solaireos.island");            // centre island: now playing, timers
bar.addWidget("org.kde.plasma.panelspacer");

var tray = bar.addWidget("org.kde.plasma.systemtray");
bar.addWidget("org.solaireos.controlcentre");      // Control Centre toggle
var clock = bar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d MMM");
clock.writeConfig("dateDisplayFormat", "BesideTime");

// ---------- Floating dock ----------
var dock = new Panel;
dock.location = "bottom";
dock.height = Math.round(gridUnit * 3.6);
dock.floating = true;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:google-chrome.desktop",
    "applications:solaire-gamemode.desktop",
    "applications:steam.desktop",
    "applications:discord.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:systemsettings.desktop"
].join(","));
tasks.writeConfig("showOnlyCurrentDesktop", "false");
tasks.writeConfig("iconSpacing", "2");
dock.addWidget("org.kde.plasma.marginsseparator");
dock.addWidget("org.kde.plasma.trash");

// ---------- Desktop: wallpaper + widgets (top-left, like the mockup) ----------
var desk = desktops()[0];
desk.wallpaperPlugin = "org.kde.image";
desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
desk.writeConfig("Image", "file:///usr/share/wallpapers/Solaire/");

var u = gridUnit;
desk.addWidget("org.kde.plasma.calendar", u, u * 3, u * 9, u * 9);
desk.addWidget("org.kde.plasma.weather", u * 11, u * 3, u * 9, u * 9);
desk.addWidget("org.kde.plasma.mediaframe", u, u * 13, u * 19, u * 7);
