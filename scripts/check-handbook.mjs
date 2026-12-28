import { readFileSync } from "node:fs";
import { resolve } from "node:path";
const root = process.argv[2];
if (!root) throw Error("Usage: node check-handbook.mjs HANDBOOK");
const read = (file) => readFileSync(resolve(root, "docs", file), "utf8");
const chapter = read("userhb_6_14.adoc");
const formula =
  "MANDATORY CONSTRAINT DEFINED (Windrichtung) == (Windgeschwindigkeit > 0);";
const wind = chapter.split("web-component::interlis-wind[]");
if (wind.length !== 2 || wind[0].split(formula).length !== 2)
  throw Error("userhb_6_14.adoc: Windversuch und Bedingung abgleichen");
const roles = JSON.parse(read("labs/bergbahnen/lab.json"));
const choices = ["Betreiberin -<> {1}", "Betreiberin -<> {1..2}"];
if (
  JSON.stringify(roles.control.choices) !== JSON.stringify(choices) ||
  !roles.initialCode.includes("Bahn -- {*} Bergbahn;")
)
  throw Error("Betreiberinnenversuch und Bergbahnen abgleichen");
