// META: global=window,dedicatedworker,jsshell
// META: script=/wasm/jsapi/wasm-module-builder.js

// The WebAssemblyCompileOptions argument is converted by Web IDL:
//
//   dictionary WebAssemblyCompileOptions {
//       USVString? importedStringConstants = null;
//       sequence<USVString> builtins = [];
//   };

let emptyModuleBinary;
let builtinsModuleBinary;
setup(() => {
  emptyModuleBinary = new WasmModuleBuilder().toBuffer();

  const builder = new WasmModuleBuilder();
  builder.addImportedGlobal("constants", "c", kWasmExternRef, false);
  builder.addImportedGlobal("5", "c", kWasmExternRef, false);
  builder.addImport("wasm:js-string", "test",
                    {params: [kWasmExternRef], results: [kWasmI32]});
  builtinsModuleBinary = builder.toBuffer();
});

// The imports of the module that are not provided by the compile options.
function remainingImports(options) {
  const module = new WebAssembly.Module(builtinsModuleBinary, options);
  return WebAssembly.Module.imports(module).map(i => i.module);
}

const allImports = ["constants", "5", "wasm:js-string"];

for (const [name, value] of [["a number", 5],
                             ["a string", "builtins"],
                             ["a boolean", true],
                             ["a symbol", Symbol()]]) {
  test(() => {
    assert_throws_js(TypeError, () => WebAssembly.validate(emptyModuleBinary, value));
  }, `validate: options is ${name}`);

  test(() => {
    assert_throws_js(TypeError, () => new WebAssembly.Module(emptyModuleBinary, value));
  }, `Module constructor: options is ${name}`);

  promise_test(t => {
    return promise_rejects_js(t, TypeError, WebAssembly.compile(emptyModuleBinary, value));
  }, `compile: options is ${name}`);

  promise_test(t => {
    return promise_rejects_js(t, TypeError, WebAssembly.instantiate(emptyModuleBinary, {}, value));
  }, `instantiate: options is ${name}`);
}

test(() => {
  assert_true(WebAssembly.validate(emptyModuleBinary, undefined));
  assert_true(WebAssembly.validate(emptyModuleBinary, null));
  assert_array_equals(remainingImports(undefined), allImports);
  assert_array_equals(remainingImports(null), allImports);
}, "options is undefined or null");

promise_test(async () => {
  // The overload that takes a Module has no options argument.
  const module = new WebAssembly.Module(emptyModuleBinary);
  const instance = await WebAssembly.instantiate(module, {}, 5);
  assert_true(instance instanceof WebAssembly.Instance);
}, "instantiate with a Module ignores a third argument");

test(() => {
  const log = [];
  const handler = new Proxy({}, {
    get(_, trap) {
      return (...args) => {
        log.push(`${trap} ${typeof args[1] === "string" ? args[1] : ""}`.trim());
        return Reflect[trap](...args);
      };
    },
  });
  const options = new Proxy({builtins: [], importedStringConstants: null}, handler);
  assert_true(WebAssembly.validate(emptyModuleBinary, options));
  assert_array_equals(log, ["get builtins", "get importedStringConstants"]);
}, "options members are read with Get, in lexicographic order");

for (const [name, value] of [["a number", 5],
                             ["a string", "js-string"],
                             ["an object without Symbol.iterator", {}],
                             ["an array-like object", {length: 1, 0: "js-string"}]]) {
  test(() => {
    assert_throws_js(TypeError, () => WebAssembly.validate(emptyModuleBinary, {builtins: value}));
    assert_throws_js(TypeError, () => new WebAssembly.Module(emptyModuleBinary, {builtins: value}));
  }, `builtins is ${name}`);
}

test(() => {
  const log = [];
  const builtins = {
    [Symbol.iterator]() {
      log.push("@@iterator");
      let done = false;
      return {
        next() {
          log.push("next");
          if (done) return {done: true};
          done = true;
          return {
            done: false,
            value: {
              toString() {
                log.push("toString");
                return "js-string";
              },
            },
          };
        },
      };
    },
  };
  assert_array_equals(remainingImports({builtins}), ["constants", "5"]);
  assert_array_equals(log, ["@@iterator", "next", "toString", "next"]);
}, "builtins is read from an iterable and its elements are converted to strings");

test(() => {
  const builtins = ["js-string"];
  builtins[Symbol.iterator] = function* () {};
  assert_array_equals(remainingImports({builtins}), allImports);
}, "builtins uses the iterator of an array");

test(() => {
  const error = new Error("toString");
  const builtins = [{ toString() { throw error; } }];
  assert_throws_exactly(error, () => WebAssembly.validate(emptyModuleBinary, {builtins}));
  assert_throws_exactly(error, () => new WebAssembly.Module(emptyModuleBinary, {builtins}));
}, "builtins element conversion throws");

test(() => {
  assert_array_equals(remainingImports({importedStringConstants: undefined}), allImports);
  assert_array_equals(remainingImports({importedStringConstants: null}), allImports);
}, "importedStringConstants is undefined or null");

test(() => {
  assert_array_equals(remainingImports({importedStringConstants: 5}),
                      ["constants", "wasm:js-string"]);
  assert_array_equals(
      remainingImports({importedStringConstants: { toString() { return "constants"; } }}),
      ["5", "wasm:js-string"]);
}, "importedStringConstants is converted to a string");

test(() => {
  const error = new Error("toString");
  const importedStringConstants = { toString() { throw error; } };
  assert_throws_exactly(error, () => WebAssembly.validate(emptyModuleBinary, {importedStringConstants}));
  assert_throws_exactly(error, () => new WebAssembly.Module(emptyModuleBinary, {importedStringConstants}));
}, "importedStringConstants conversion throws");
