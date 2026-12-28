import { readFileSync, writeFileSync, mkdirSync, readdirSync } from "node:fs";
import { createHash } from "node:crypto";
import { resolve, join } from "node:path";
const [lab, web, target] = process.argv.slice(2);
if (!target)
  throw Error("Usage: node components.mjs LAB_DIST WEB_COMPONENTS SITE");
const folders = {
  lab,
  diagram: join(web, "diagram"),
  runtime: join(web, "runtime"),
};
const files = new Map();
for (const [name, dir] of Object.entries(folders)) {
  const info = JSON.parse(readFileSync(join(dir, "component.json")));
  if (
    info.version !==
      (name === "lab" ? "2.1.0" : name === "diagram" ? "1.1.0" : "1.0.0") ||
    info.name !== name ||
    info.api !== 1 ||
    info.protocol !== "interlis.compiler/3.1"
  )
    throw Error("Incompatible " + name);
  function collect(path = "") {
    for (const f of readdirSync(join(dir, path), { withFileTypes: true }).sort(
      (a, b) => a.name.localeCompare(b.name, "en"),
    )) {
      const key = join(path, f.name);
      if (f.isDirectory()) {
        if (name !== "lab" || key !== "compiler-types") collect(key);
        continue;
      }
      if (!f.isFile()) throw Error("Invalid entry " + key);
      if (name === "lab" && key.endsWith(".d.ts")) continue;
      files.set(name + "/" + key, readFileSync(join(dir, key)));
    }
  }
  collect();
}
for (const file of [
  "runtime/compiler-service.js",
  "runtime/compiler-client.js",
  "runtime/worker.js",
  "runtime/interlis-compiler.wasm",
  "runtime/interlis-compiler.wasm-runtime.js",
  "runtime/LICENSE",
  "lab/LICENSE",
  "lab/compiler.js",
  "lab/edit.js",
  "lab/cardinality.js",
  "lab/wind.js",
  "lab/scene.js",
  "lab/lab.js",
]) {
  if (!files.get(file)?.length) throw Error("Missing " + file);
}
for (const [name, fn, entry] of [
  ["lab", "registerLab", "interlis-lab.js"],
  ["diagram", "registerDiagram", "element.js"],
]) {
  if (!files.has(name + "/" + entry)) throw Error("Missing " + entry);
  files.set(
    name + "/register.js",
    Buffer.from(`import {${fn}} from './${entry}'
${fn}({loadCompiler:()=>import('../runtime/compiler-service.js')})
`),
  );
}
// Each projection follows its own Lab in the book. The named slot moves it
// inside the disclosure without coupling either component to a specific peer.
files.set(
  "diagram/register.js",
  Buffer.concat([
    files.get("diagram/register.js"),
    Buffer.from(`
for (const view of document.querySelectorAll('interlis-diagram[data-mode="projection"]')) {
 const lab=view.previousElementSibling
 if(!lab?.matches("interlis-lab")) continue
 view.slot="projection"
 lab.append(view)
 lab.addEventListener("lab-projection",event=>{view.projection=event.detail.graph})
}
`),
  ]),
);
const hash = createHash("sha256");
for (const [path, data] of files)
  hash.update(path + "\0" + data.length + "\0").update(data);
const id = "v" + hash.digest("hex").slice(0, 16);
const out = resolve(target, "components", id);
for (const [p, data] of files) {
  mkdirSync(resolve(out, p, ".."), { recursive: true });
  writeFileSync(resolve(out, p), data);
}
writeFileSync(
  resolve(target, "web-components.yml"),
  `root: components
elements:
  interlis-wind:
    module: ${id}/lab/wind.js
    assets: [${id}/lab]
  interlis-cardinality:
    module: ${id}/lab/cardinality.js
    assets: [${id}/lab]
  interlis-lab:
    module: ${id}/lab/register.js
    files: [src]
    assets: [${id}/lab, ${id}/runtime]
  interlis-diagram:
    module: ${id}/diagram/register.js
    files: [src]
    assets: [${id}/diagram, ${id}/runtime]
`,
);
console.log(id);
