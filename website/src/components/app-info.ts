import { statSync } from "node:fs";
import { join } from "node:path";

/** Bump these when the APKs in public/ are replaced. */
export const app = {
  version: "1.1.0",
  minAndroid: "7",
  apk: "/outgrow.apk",
  apkOldPhones: "/outgrow-older-phones.apk",
  site: "https://outgroww.vercel.app",
  issues: "https://github.com/dhruwayush/Outgrow/issues",
};

/** Read from the file itself, so the page can't quote the wrong size. */
export const apkSize = `${Math.round(statSync(join(process.cwd(), "public", app.apk)).size / 1e6)} MB`;
