// Enable userChrome.css / userContent.css customizations.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Prefer a dark UI so the wallust tint sits on a dark base.
user_pref("browser.theme.toolbar-theme", 0);   // 0 = dark
user_pref("browser.theme.content-theme", 0);   // 0 = dark
user_pref("ui.systemUsesDarkTheme", 1);
