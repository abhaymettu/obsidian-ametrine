// The browser-feature scan the Obsidian community theme review runs on theme.css.
// Target: Obsidian 1.7.4 (Electron 32, Chromium 128). Any warning fails the check.
export default {
  plugins: ["stylelint-no-unsupported-browser-features"],
  rules: {
    "plugin/no-unsupported-browser-features": [true, { browsers: "chrome 128", severity: "warning" }],
  },
};
