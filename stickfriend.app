# StickFriend
A Flie That Gives Access To Adobe Animate, Make A Stick Figure

const { app, BrowserWindow, dialog } = require("electron");
const path = require("node:path");

const MINIMUM_MAC_VERSION = "10.15.8";

function compareVersions(current, minimum) {
  const a = current.split(".").map(Number);
  const b = minimum.split(".").map(Number);

  for (let i = 0; i < Math.max(a.length, b.length); i++) {
    const currentPart = a[i] || 0;
    const minimumPart = b[i] || 0;

    if (currentPart > minimumPart) return 1;
    if (currentPart < minimumPart) return -1;
  }

  return 0;
}

let macIsCompatible = false;

function createWindow() {
  const window = new BrowserWindow({
    width: 1200,
    height: 800,
    minWidth: 800,
    minHeight: 600,
    title: "STICK FRIEND",
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false
    }
  });

  window.loadFile(path.join(__dirname, "index.html"));
}

app.whenReady().then(() => {
  // STICK FRIEND Mac Edition only
  if (process.platform !== "darwin") {
    dialog.showErrorBox(
      "Unsupported Computer",
      "This version of STICK FRIEND is for Mac computers."
    );

    app.quit();
    return;
  }

  // Get the actual macOS version
  const macVersion = process.getSystemVersion();

  // Check minimum supported version
  if (compareVersions(macVersion, MINIMUM_MAC_VERSION) < 0) {
    dialog.showErrorBox(
      "STICK FRIEND Update Required",
      "STICK FRIEND requires macOS 10.15.8 or newer.\n\n" +
      "Your current version: " + macVersion
    );

    app.quit();
    return;
  }

  macIsCompatible = true;

  // Compatible Mac: Start STICK FRIEND
  createWindow();
});

app.on("activate", () => {
  if (
    macIsCompatible &&
    BrowserWindow.getAllWindows().length === 0
  ) {
    createWindow();
  }
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") {
    app.quit();
  }
});
