// Everforest Dark Medium (Nthx) — prefs the theme needs. Place next to chrome/ in the profile folder.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);   // load userChrome.css / userContent.css
user_pref("browser.theme.toolbar-theme", 0);       // dark toolbars/menus (the CSS recolours a dark base)
user_pref("browser.theme.content-theme", 0);       // dark about: pages and form controls
user_pref("layout.css.prefers-color-scheme.content-override", 0);  // websites see "prefers-color-scheme: dark"
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("widget.windows.mica", false);           // Windows 11: opaque, not Mica, so our frame colour is exact
