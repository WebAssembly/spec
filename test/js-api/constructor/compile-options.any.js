// META: global=window,dedicatedworker,jsshell
// META: script=/wasm/jsapi/wasm-module-builder.js

let emptyModuleBinary;
setup(() => {
  emptyModuleBinary = new WasmModuleBuilder().toBuffer();
});

const optionsError = new Error("options getter");

function throwingOptions() {
  return {
    get builtins() {
      throw optionsError;
    },
  };
}

test(() => {
  assert_throws_exactly(optionsError, () => WebAssembly.validate(emptyModuleBinary, throwingOptions()));
}, "validate: options getter throws");

promise_test(t => {
  return promise_rejects_exactly(t, optionsError, WebAssembly.compile(emptyModuleBinary, throwingOptions()));
}, "compile: options getter throws");

promise_test(t => {
  return promise_rejects_exactly(t, optionsError, WebAssembly.instantiate(emptyModuleBinary, {}, throwingOptions()));
}, "instantiate: options getter throws");

test(() => {
  assert_throws_exactly(optionsError, () => new WebAssembly.Module(emptyModuleBinary, throwingOptions()));
}, "Module constructor: options getter throws");

const duplicateBuiltins = { builtins: ["js-string", "js-string"] };

test(() => {
  assert_false(WebAssembly.validate(emptyModuleBinary, duplicateBuiltins));
}, "validate: duplicate builtin set names");

promise_test(t => {
  return promise_rejects_js(t, WebAssembly.CompileError, WebAssembly.compile(emptyModuleBinary, duplicateBuiltins));
}, "compile: duplicate builtin set names");

promise_test(t => {
  return promise_rejects_js(t, WebAssembly.CompileError, WebAssembly.instantiate(emptyModuleBinary, {}, duplicateBuiltins));
}, "instantiate: duplicate builtin set names");

test(() => {
  assert_throws_js(WebAssembly.CompileError, () => new WebAssembly.Module(emptyModuleBinary, duplicateBuiltins));
}, "Module constructor: duplicate builtin set names");

test(() => {
  // Different names for the same builtin set are not duplicates.
  assert_true(WebAssembly.validate(emptyModuleBinary, { builtins: ["js-string", "js/string"] }));
}, "validate: different names for the same builtin set");
