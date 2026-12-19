// META: global=window,dedicatedworker,jsshell
// META: script=/wasm/jsapi/wasm-module-builder.js

// exnref values cannot be passed to or from JavaScript. get and set throw a
// TypeError for a table of exnref before they convert any argument. grow
// throws only when it is given a value, after it converts the delta.

function exnrefTable(type) {
  const builder = new WasmModuleBuilder();
  builder.addTable(type, 1, 10).exportAs("table");
  const buffer = builder.toBuffer();
  return new WebAssembly.Instance(new WebAssembly.Module(buffer)).exports.table;
}

function loggedNumber(log, name, value) {
  return {
    valueOf() {
      log.push(name);
      return value;
    },
  };
}

for (const [type, name] of [[kWasmExnRef, "exnref"],
                            [kWasmNullExnRef, "nullexnref"]]) {
  test(() => {
    const table = exnrefTable(type);
    assert_equals(table.length, 1);
  }, `length of ${name} table`);

  test(() => {
    const table = exnrefTable(type);
    const log = [];
    assert_throws_js(TypeError, () => table.get(loggedNumber(log, "index", 0)));
    assert_throws_js(TypeError, () => table.get(5));
    assert_array_equals(log, []);
  }, `get on ${name} table`);

  test(() => {
    const table = exnrefTable(type);
    const log = [];
    assert_throws_js(TypeError, () => table.set(loggedNumber(log, "index", 0)));
    assert_throws_js(TypeError, () => table.set(loggedNumber(log, "index", 0), null));
    assert_throws_js(TypeError, () => table.set(5));
    assert_array_equals(log, []);
  }, `set on ${name} table`);

  test(() => {
    const table = exnrefTable(type);
    const log = [];
    assert_throws_js(TypeError, () => table.grow(loggedNumber(log, "delta", 1), null));
    assert_array_equals(log, ["delta"]);
    assert_equals(table.length, 1);
  }, `grow with a value on ${name} table`);

  test(() => {
    const table = exnrefTable(type);
    assert_equals(table.grow(1), 1);
    assert_equals(table.grow(2, undefined), 2);
    assert_equals(table.length, 4);
  }, `grow without a value on ${name} table`);
}
