import { readFileSync, readdirSync } from "node:fs";
import { resolve } from "node:path";
const dir = resolve(process.argv[2], "docs");
for (const name of readdirSync(dir).filter(n => n.endsWith(".adoc"))) {
  const source = readFileSync(resolve(dir, name), "utf8");
  if (/^web-component::interlis-/m.test(source))
    throw Error(name + ": Interaktive Komponente im statischen Handbuch");
  if (name === "userhb_6_14.adoc" && !source.includes(
    "MANDATORY CONSTRAINT DEFINED (Windrichtung) == (Windgeschwindigkeit > 0);"
  )) throw Error("Windbedingung fehlt");
}
