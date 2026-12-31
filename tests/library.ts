import { readFileSync } from "node:fs";
import { join } from "node:path";

/** Runs one of the `.pragma library` files outside of Qt and returns some of its functions. */
export const loadLibrary = <T>(name: string, exports: string[]): T => {
  const source = readFileSync(join(import.meta.dir, "../qml", name), "utf8");
  return new Function(
    `${source.replace(".pragma library", "")}\nreturn { ${exports.join(", ")} };`,
  )() as T;
};
