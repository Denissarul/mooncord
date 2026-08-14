// sync-vencord.mjs
// Copies the locally-built Vencord desktop files into Vesktop's vencordFiles
// directory so Vesktop uses YOUR build (with CustomPlugins) instead of downloading.
// Usage: node sync-vencord.mjs   (run after `pnpm build` in the Vencord folder)

import { cpSync, mkdirSync, writeFileSync, existsSync } from "node:fs";
import { join } from "node:path";

const VENCORD_DIST = join(import.meta.dirname, "Vencord", "dist");
const APPDATA = process.env.APPDATA || join(process.env.USERPROFILE, "AppData", "Roaming");
const TARGET = join(APPDATA, "Vesktop", "sessionData", "vencordFiles");

const FILES = [
    "vencordDesktopMain.js",
    "vencordDesktopPreload.js",
    "vencordDesktopRenderer.js",
    "vencordDesktopRenderer.css",
];

if (!existsSync(join(VENCORD_DIST, "vencordDesktopMain.js"))) {
    console.error("Vencord not built yet. Run `pnpm build` in the Vencord folder first.");
    process.exit(1);
}

mkdirSync(TARGET, { recursive: true });
for (const f of FILES) {
    cpSync(join(VENCORD_DIST, f), join(TARGET, f), { force: true });
    console.log("copied", f);
}
writeFileSync(join(TARGET, "package.json"), "{}\n");
console.log("\nDone. Vesktop will now load your local Vencord build.");
console.log("Custom plugins folder:", join(APPDATA, "Vesktop", "Vencord", "customPlugins"));
