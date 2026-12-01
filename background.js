// Name of the native messaging host installed by native/install.sh.
const NATIVE_HOST = "zen_open_in_default_browser";

const MENU_LINK = "open-link-default-browser";
const MENU_PAGE = "open-page-default-browser";
const MENU_TAB = "open-tab-default-browser";

// Only web URLs are handed to the OS, never file:, javascript:, about: etc.
function isWebUrl(url) {
  try {
    const { protocol } = new URL(url);
    return protocol === "http:" || protocol === "https:";
  } catch {
    return false;
  }
}

function notify(message) {
  return browser.notifications.create({
    type: "basic",
    iconUrl: "icon.svg",
    title: "Open in Default Browser",
    message,
  });
}

async function openInDefaultBrowser(url) {
  if (!isWebUrl(url)) {
    await notify(`Only http/https links can be opened: ${url}`);
    return;
  }
  try {
    const reply = await browser.runtime.sendNativeMessage(NATIVE_HOST, { url });
    if (!reply?.ok) {
      await notify(`Failed to open link: ${reply?.error ?? "unknown error"}`);
    }
  } catch (err) {
    console.error("Native host error:", err);
    await notify(
      "Native helper not found. Run native/install.sh from the extension repo, then restart Zen."
    );
  }
}

function createMenus() {
  browser.menus.removeAll().then(() => {
    browser.menus.create({
      id: MENU_LINK,
      title: "Open Link in &Default Browser",
      contexts: ["link"],
    });
    browser.menus.create({
      id: MENU_PAGE,
      title: "Open Page in &Default Browser",
      contexts: ["page"],
      documentUrlPatterns: ["http://*/*", "https://*/*"],
    });
    browser.menus.create({
      id: MENU_TAB,
      title: "Open Tab in &Default Browser",
      contexts: ["tab"],
    });
  });
}

browser.menus.onClicked.addListener((info, tab) => {
  switch (info.menuItemId) {
    case MENU_LINK:
      openInDefaultBrowser(info.linkUrl);
      break;
    case MENU_PAGE:
      openInDefaultBrowser(info.pageUrl);
      break;
    case MENU_TAB:
      openInDefaultBrowser(tab?.url);
      break;
  }
});

browser.runtime.onInstalled.addListener(createMenus);
browser.runtime.onStartup.addListener(createMenus);
