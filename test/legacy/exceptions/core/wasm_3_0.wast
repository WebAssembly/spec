;; Test that legacy exception handling remains usable with WebAssembly 2.0 and 3.0 features.

;; Sign extension and non-trapping float-to-int conversions (2.0)

(module
  (tag $e (param i32 i64))

  (func (export "signext-and-sat") (param i32 i64 f32 f64) (result i32 i64)
    try (result i32 i64)
      (i32.add
        (i32.extend8_s (local.get 0))
        (i32.trunc_sat_f32_s (local.get 2))
      )
      (i64.add
        (i64.extend32_s (local.get 1))
        (i64.trunc_sat_f64_u (local.get 3))
      )
      (throw $e)
    catch $e
    end
  )
)
(assert_return
  (invoke "signext-and-sat" (i32.const 0xff) (i64.const 0xffffffff) (f32.const 10.5) (f64.const -5.0))
  (i32.const 9)
  (i64.const -1)
)


;; Multi-value (2.0)

(module
  (tag $e (param i32 i64))

  (func (export "multi-value") (param i32) (result i32 i64)
    (local.get 0)
    try (param i32) (result i32 i64)
      (i64.const 100)
      (throw $e)
    catch $e
    end
  )
)
(assert_return (invoke "multi-value" (i32.const 7)) (i32.const 7) (i64.const 100))


;; Reference types and multiple tables (2.0)

(module
  (table $t0 1 funcref)
  (table $t1 1 funcref)
  (tag $e (param funcref))

  (elem declare func $f)
  (func $f (result i32)
    (i32.const 55)
  )

  (func (export "reftypes-and-tables") (result i32)
    (local $fn funcref)
    (drop (table.grow $t1 (ref.null func) (i32.const 1)))
    (table.set $t1 (i32.const 1)
      (select (result funcref) (ref.func $f) (ref.null func) (i32.const 1))
    )
    try (result funcref)
      (throw $e (table.get $t1 (i32.const 1)))
    catch $e
    end
    (local.set $fn)
    (i32.add
      (i32.add (table.size $t0) (table.size $t1))
      (i32.add
        (ref.is_null (ref.null extern))
        (ref.is_null (local.get $fn))
      )
    )
  )
)
(assert_return (invoke "reftypes-and-tables") (i32.const 4))


;; Bulk memory and table operations (2.0)

(module
  (memory 1)
  (data $d "\0a\14\1e\28")
  (table 3 funcref)
  (elem $el func $f0 $f1)

  (func $f0 (result i32) (i32.const 1))
  (func $f1 (result i32) (i32.const 2))
  (tag $e)

  (func (export "bulk-ops") (result i32)
    (memory.fill (i32.const 0) (i32.const 0) (i32.const 16))
    (memory.init $d (i32.const 0) (i32.const 0) (i32.const 4))
    (memory.copy (i32.const 4) (i32.const 0) (i32.const 4))
    (data.drop $d)

    (table.fill 0 (i32.const 0) (ref.null func) (i32.const 3))
    (table.init $el (i32.const 0) (i32.const 0) (i32.const 2))
    (table.copy (i32.const 2) (i32.const 1) (i32.const 1))
    (elem.drop $el)

    try
      try
        (throw $e)
      catch_all
        (rethrow 0)
      end
    catch $e
    end
    (i32.add (i32.load8_u (i32.const 5)) (call_indirect (result i32) (i32.const 2)))
  )
)
(assert_return (invoke "bulk-ops") (i32.const 22))


;; Fixed-width SIMD (2.0)

(module
  (memory 1)
  (tag $e (param v128))

  (func (export "simd") (result i32)
    (v128.store (i32.const 0) (v128.const i32x4 1 2 3 4))
    try (result v128)
      (i32x4.add (v128.load (i32.const 0)) (v128.const i32x4 10 20 30 40))
      (throw $e)
    catch $e
    end
    (i32x4.extract_lane 2)
  )
)
(assert_return (invoke "simd") (i32.const 33))


;; Extended constant expressions (3.0)

(module
  (global $base i32 (i32.const 5))
  (global $computed i32 (i32.add (i32.mul (i32.const 6) (i32.const 7)) (global.get $base)))
  (tag $e (param i32))

  (func (export "ext-const") (result i32)
    try (result i32)
      (throw $e (global.get $computed))
    catch $e
    end
  )
)
(assert_return (invoke "ext-const") (i32.const 47))


;; Tail calls (3.0)

(module
  (type $fn (func (param i32) (result i32)))
  (table 1 funcref)
  (elem (i32.const 0) $inc)
  (tag $e (param i32))

  (func $inc (type $fn)
    (i32.add (local.get 0) (i32.const 1))
  )

  (func $callee-throw (param i32) (result i32)
    (throw $e (local.get 0))
  )

  (func (export "tail-call-catch") (param i32) (result i32)
    try (result i32)
      (return_call $callee-throw (local.get 0))
    catch $e
    end
  )

  (func (export "tail-call-indirect") (param i32) (result i32)
    try $outer (result i32)
      try (result i32)
        (return_call_indirect (type $fn) (local.get 0) (i32.const 0))
      delegate $outer
    catch $e
    end
  )
)
(assert_exception (invoke "tail-call-catch" (i32.const 1)))
(assert_return (invoke "tail-call-indirect" (i32.const 41)) (i32.const 42))


;; Multiple memories (3.0)

(module
  (memory $m0 1)
  (memory $m1 1)
  (data (memory $m1) (i32.const 0) "\2a\00\00\00")
  (tag $e (param i32))

  (func (export "multi-memory") (result i32)
    (memory.copy $m0 $m1 (i32.const 8) (i32.const 0) (i32.const 4))
    (i32.store $m1 (i32.const 4) (i32.load $m0 (i32.const 8)))
    try (result i32)
      (throw $e (i32.load $m1 (i32.const 4)))
    catch $e
    end
  )
)
(assert_return (invoke "multi-memory") (i32.const 42))


;; 64-bit address space / Memory64 (3.0)

(module
  (memory $m64 i64 1)
  (table $t64 i64 2 funcref)
  (tag $e (param i64))

  (func (export "memory64") (result i64)
    (i32.store $m64 (i64.const 16) (i32.const 70))
    (drop (table.get $t64 (i64.const 0)))
    try (result i64)
      (i64.add
        (i64.extend_i32_s (i32.load $m64 (i64.const 16)))
        (i64.add (memory.size $m64) (table.size $t64))
      )
      (throw $e)
    catch $e
    end
  )
)
(assert_return (invoke "memory64") (i64.const 73))


;; Typed function references (3.0)

(module
  (type $f (func (param i32) (result i32)))
  (table 1 (ref $f) (ref.func $inc))
  (tag $e (param (ref $f)))

  (func $inc (type $f)
    (i32.add (local.get 0) (i32.const 1))
  )

  (func $tail (param (ref $f) i32) (result i32)
    (return_call_ref $f (local.get 1) (local.get 0))
  )

  (func (export "typed-funcref") (param i32) (result i32)
    (local $opt (ref null $f))
    (local $fn (ref $f))
    (local.set $opt (table.get 0 (i32.const 0)))
    (local.set $fn
      (block $nonnull (result (ref $f))
        (br_on_non_null $nonnull (local.get $opt))
        (ref.as_non_null (ref.func $inc))
      )
    )
    (block $isnull
      (drop (br_on_null $isnull (local.get $opt)))
    )
    try (result i32)
      (throw $e (local.get $fn))
    catch $e
      (call $tail (call_ref $f (local.get 0) (local.get $fn)))
    end
  )
)
(assert_return (invoke "typed-funcref" (i32.const 10)) (i32.const 12))


;; Garbage collection (3.0)

(module
  (rec
    (type $base (sub (struct (field $x (mut i32)))))
    (type $sub (sub $base (struct (field $x (mut i32)) (field $y i32))))
    (type $arr (array (mut i32)))
  )

  (global $g (ref $sub) (struct.new $sub (i32.const 10) (i32.const 20)))
  (tag $e (param (ref $base)))

  (func (export "gc") (result i32)
    (local $b0 (ref $base))
    (local $b (ref $base))
    (local $a (ref $arr))
    (local $i i31ref)
    (local $ext externref)
    (local.set $b0 (struct.new_default $base))
    (struct.set $base $x (local.get $b0) (i32.const 5))
    (local.set $a (array.new_fixed $arr 2 (i32.const 3) (i32.const 4)))
    (local.set $i (ref.i31 (i32.const -7)))
    (local.set $ext (extern.convert_any (local.get $i)))

    try (result i32)
      (throw $e (global.get $g))
    catch $e
      (local.set $b)
      (block $cast_fail (result anyref)
        (drop (br_on_cast_fail $cast_fail anyref i31ref (local.get $a)))
        (unreachable)
      )
      (drop)
      (i32.add
        (i32.add
          (struct.get $sub $y
            (block $cast_ok (result (ref $sub))
              (drop (br_on_cast $cast_ok anyref (ref $sub) (local.get $b)))
              (return (i32.const 0))
            )
          )
          (i32.add
            (struct.get $base $x (local.get $b0))
            (array.get $arr (local.get $a) (i32.const 1))
          )
        )
        (i32.add
          (i32.add (array.len (local.get $a)) (ref.test (ref $sub) (local.get $b)))
          (i32.add
            (i31.get_s (ref.cast i31ref (any.convert_extern (local.get $ext))))
            (ref.eq (local.get $b) (global.get $g))
          )
        )
      )
    end
  )
)
(assert_return (invoke "gc") (i32.const 26))


;; Relaxed SIMD (3.0)

(module
  (tag $e (param v128))

  (func (export "relaxed-simd") (result i32)
    try (result v128)
      (f32x4.relaxed_madd
        (v128.const f32x4 2.0 0.0 0.0 0.0)
        (v128.const f32x4 3.0 0.0 0.0 0.0)
        (v128.const f32x4 4.0 0.0 0.0 0.0)
      )
      (throw $e)
    catch $e
      (i8x16.relaxed_swizzle
        (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15)
      )
      (i32x4.relaxed_trunc_f32x4_s)
    end
    (i32x4.extract_lane 0)
  )
)
(assert_return (invoke "relaxed-simd") (i32.const 10))


;; Custom annotations (3.0)

(module
  (@custom "note" "legacy-eh")
  (@note "ok")
  (tag $e)

  (func (export "annotations") (result i32)
    try (result i32)
      (throw $e)
    catch $e
      (i32.const 1)
    end
  )
)
(assert_return (invoke "annotations") (i32.const 1))
