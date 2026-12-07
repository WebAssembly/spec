// META: global=window,dedicatedworker,jsshell,shadowrealm
// META: script=/wasm/jsapi/wasm-module-builder.js

test(() => {
  let builder = new WasmModuleBuilder();

  // Import a string constant
  builder.addImportedGlobal("constants", "constant", kWasmExternRef, false);

  // Import the legacy builtin function
  builder.addImport(
    "wasm:js-string",
    "test",
    {params: [kWasmExternRef], results: [kWasmI32]});

  let buffer = builder.toBuffer();
  let module = new WebAssembly.Module(buffer, {
    builtins: ["js-string"],
    importedStringConstants: "constants"
  });
  let imports = WebAssembly.Module.imports(module);

  // All imports that refer to a builtin module are suppressed from import
  // reflection.
  assert_equals(imports.length, 0);
});

test(() => {
  let builder = new WasmModuleBuilder();

  // Import a string constant
  builder.addImportedGlobal("constants", "constant", kWasmExternRef, false);

  // Import the modern builtin function
  builder.addImport(
    "wasm:js/String",
    "test",
    {params: [kWasmExternRef], results: [kWasmI32]});

  // Import the non-enabled builtin function
  builder.addImport(
    "wasm:js-string",
    "test",
    {params: [kWasmExternRef], results: [kWasmI32]});

  let buffer = builder.toBuffer();
  let module = new WebAssembly.Module(buffer, {
    builtins: ["js/String"],
    importedStringConstants: "constants"
  });
  let imports = WebAssembly.Module.imports(module);

  // Only imports that refer to an enabled builtin set are suppressed from
  // import reflection.
  assert_equals(imports.length, 1);
  assert_equals(imports[0].module, "wasm:js-string");
});
