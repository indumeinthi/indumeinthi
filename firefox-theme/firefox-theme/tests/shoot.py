"""
Visual check for the Firefox theme. Launches a throw-away profile with chrome/ + user.js installed,
then screenshots the browser UI (chrome context) and pages (content context).

  python shoot.py <firefox-theme dir | none> <outdir> [scene,scene,...]
Env: FIREFOX_BIN (dir containing firefox + geckodriver), needs `pip install selenium`.
Scenes: tabs, urlbar, newtab, prefs, addons, config, sidebar, bookmarks
"""
import os, sys, shutil, tempfile, time
from selenium import webdriver
from selenium.webdriver.firefox.options import Options
from selenium.webdriver.firefox.service import Service

BIN = os.environ.get("FIREFOX_BIN", "/opt/mamba/envs/ff/bin")
theme, out = sys.argv[1], sys.argv[2]
scenes = (sys.argv[3] if len(sys.argv) > 3 else "tabs,urlbar,newtab,prefs").split(",")
os.makedirs(out, exist_ok=True)
prof = tempfile.mkdtemp(prefix="ffprof_")
extra = ('user_pref("browser.shell.checkDefaultBrowser", false);\nuser_pref("browser.aboutwelcome.enabled", false);\n'
         'user_pref("datareporting.policy.dataSubmissionEnabled", false);\nuser_pref("network.proxy.type", 0);\n'
         'user_pref("browser.tabs.warnOnClose", false);\nuser_pref("browser.startup.homepage_override.mstone", "ignore");\n'
         'user_pref("browser.toolbars.bookmarks.visibility", "always");\nuser_pref("browser.newtabpage.activity-stream.feeds.topsites", true);\n'
         'user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);\nuser_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);\n'
         'user_pref("browser.aboutConfig.showWarning", false);\nuser_pref("browser.urlbar.suggest.searches", false);\n')
userjs = ""
if theme != "none":
    shutil.copytree(os.path.join(theme, "chrome"), os.path.join(prof, "chrome"))
    userjs = open(os.path.join(theme, "user.js"), encoding="utf8").read()
open(os.path.join(prof, "user.js"), "w").write(userjs + extra)

o = Options(); o.binary_location = BIN + "/firefox"; o.add_argument("-profile"); o.add_argument(prof); o.add_argument("--headless")
os.environ["MOZ_HEADLESS"] = "1"; os.environ["MOZ_REMOTE_ALLOW_SYSTEM_ACCESS"] = "1"
d = webdriver.Firefox(options=o, service=Service(BIN + "/geckodriver"))
d.set_window_size(1400, 900)

def chrome(name):
    d.set_context("chrome"); time.sleep(1.2); d.save_screenshot(f"{out}/{name}.png"); d.set_context("content"); print("shot", name, flush=True)
def content(name):
    d.set_context("content"); time.sleep(1.2); d.save_screenshot(f"{out}/{name}.png"); print("shot", name, flush=True)
def chrome_js(js):
    d.set_context("chrome"); r = d.execute_script(js); d.set_context("content"); return r
PAGE = ("data:text/html,<body style='font:16px sans-serif'><h1>Plain website</h1><p>Websites keep their own colours; "
        "only selection and scrollbars follow the theme. <a href='#'>link</a></p>" + "<p>lorem ipsum </p>" * 60)
try:
    d.get(PAGE)
    for s in scenes:
        if s == "tabs":
            for u in ["about:newtab", "about:preferences", "about:addons", "about:blank"]:
                d.switch_to.new_window("tab"); d.get(u); time.sleep(1)
            chrome("tabs")
        elif s == "urlbar":
            chrome_js("gURLBar.focus(); gURLBar.value='moz'; gURLBar.startQuery();"); time.sleep(2.5); chrome("urlbar")
            chrome_js("gURLBar.blur(); gURLBar.handleRevert && gURLBar.handleRevert();")
        elif s == "probe_urlbar":
            chrome_js("gURLBar.focus(); gURLBar.value='moz'; gURLBar.startQuery();"); time.sleep(2.5)
            print(chrome_js(os.environ["PROBE_JS"]))
        elif s == "menus":
            chrome_js("PanelUI.show(); return 1"); time.sleep(2.5); chrome("appmenu")
            print(chrome_js("""const m=document.getElementById('appMenu-mainView')||document.querySelector('#appMenu-popup'); const p=document.getElementById('appMenu-popup');
              const cs=e=>e?getComputedStyle(e):null; const pc=cs(p), mc=cs(m); const b=document.querySelector('#appMenu-popup .subviewbutton');
              return JSON.stringify({popupBg:pc&&pc.backgroundColor, arrow:pc&&pc.getPropertyValue('--arrowpanel-background'), color:pc&&pc.color, btnColor:b&&cs(b).color, radius:b&&cs(b).borderRadius})"""))
            chrome_js("PanelUI.hide(); return 1")
        elif s == "newtab": d.get("about:newtab"); time.sleep(3); content("newtab_page")
        elif s == "prefs": d.get("about:preferences"); time.sleep(3); content("prefs_page")
        elif s == "addons": d.get("about:addons"); time.sleep(3); content("addons_page")
        elif s == "config": d.get("about:config"); time.sleep(3); content("config_page")
        elif s == "site": d.get(PAGE); time.sleep(1); content("site_page")
        elif s == "sidebar":
            chrome_js("SidebarController.show('viewBookmarksSidebar')"); time.sleep(2); chrome("sidebar")
            chrome_js("SidebarController.hide()")
        elif s == "find":
            d.get(PAGE); chrome_js("gBrowser.getFindBar().then(fb => { fb.open(); fb._findField.value = 'lorem'; fb._find('lorem'); }); return 1"); time.sleep(2); chrome("findbar")
finally:
    d.quit()
