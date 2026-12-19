// canva-linux starter. Canva's main process only knows win32 and darwin, so it is told win32;
// its own, unmodified code is loaded from ../canva.asar.
const path = require("path"), fs = require("fs");
const real = path.join(__dirname, "..", "canva.asar");
const main = fs.readFileSync(path.join(__dirname, "main.txt"), "utf8").trim();
Object.defineProperty(process, "platform", { value: "win32" });
const { app } = require("electron");
app.getAppPath = () => real;
require(path.join(real, main));
