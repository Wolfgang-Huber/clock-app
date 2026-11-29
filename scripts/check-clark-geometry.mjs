// Measures the live Clark numerals and fails if their boxes meet each other or the square marks.
// Requires puppeteer-core (NODE_PATH or a local install) and Chrome.
import { createRequire } from "module";

const require = createRequire(import.meta.url);
const puppeteer = require("puppeteer-core");

const base = process.argv[2] || "http://127.0.0.1:41773/";
const browser = await puppeteer.launch({
  executablePath: process.env.CHROME || "/usr/local/bin/google-chrome",
  headless: "new",
  args: ["--no-sandbox", "--disable-dev-shm-usage"]
});

try {
  const page = await browser.newPage();
  page.on("pageerror", (error) => console.error("PAGE", error));
  await page.goto(base, { waitUntil: "networkidle0" });
  await page.evaluate(() => document.fonts.ready);
  const report = await page.evaluate(async () => {
    await document.fonts.ready;
    const loaded = document.fonts.check("700 64px Cinzel");
    const geometry = clarkGeometryReport(1000);
    return { loaded, ...geometry };
  });
  console.log(JSON.stringify(report, null, 2));
  if (!report.loaded || !report.ok) process.exitCode = 1;
} finally {
  await browser.close();
}
