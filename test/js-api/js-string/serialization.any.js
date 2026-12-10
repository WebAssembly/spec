// META: global=window,dedicatedworker
// META: script=/wasm/jsapi/wasm-module-builder.js

// A module importing the "length" string builtin and exporting it again.
function lengthModuleBytes(specifier = "wasm:js-string") {
  let builder = new WasmModuleBuilder();
  builder.addImport(
    specifier,
    "length",
    {params: [kWasmExternRef], results: [kWasmI32]});
  builder.addExportOfKind("length", kExternalFunction, 0);
  return builder.toBuffer();
}

test(() => {
  let module = new WebAssembly.Module(lengthModuleBytes(), {
    builtins: ["js-string"]
  });
  let clone = structuredClone(module);

  assert_equals(WebAssembly.Module.imports(clone).length, 0);
  let instance = new WebAssembly.Instance(clone, {});
  assert_equals(instance.exports.length("abc"), 3);
}, "Cloning a module preserves its builtins");

test(() => {
  let module = new WebAssembly.Module(lengthModuleBytes("wasm:js/string"), {
    builtins: ["js/string"]
  });
  let clone = structuredClone(module);

  assert_equals(WebAssembly.Module.imports(clone).length, 0);
  let instance = new WebAssembly.Instance(clone, {});
  assert_equals(instance.exports.length("abc"), 3);
}, "Cloning a module preserves its js/string builtins");

test(() => {
  let builder = new WasmModuleBuilder();
  builder.addImportedGlobal("strings", "hello", kWasmExternRef, false);
  builder.addExportOfKind("hello", kExternalGlobal, 0);
  let module = new WebAssembly.Module(builder.toBuffer(), {
    importedStringConstants: "strings"
  });
  let clone = structuredClone(module);

  assert_equals(WebAssembly.Module.imports(clone).length, 0);
  let instance = new WebAssembly.Instance(clone, {});
  assert_equals(instance.exports.hello.value, "hello");
}, "Cloning a module preserves its imported string constants");

test(() => {
  let module = new WebAssembly.Module(lengthModuleBytes());
  let clone = structuredClone(module);

  // Cloning does not enable builtins that the module was compiled without.
  assert_equals(WebAssembly.Module.imports(clone).length, 1);
  assert_throws_js(TypeError, () => new WebAssembly.Instance(clone, {}));
}, "Cloning a module compiled without builtins does not enable them");
