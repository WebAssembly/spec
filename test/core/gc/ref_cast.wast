;; Abstract Types

(module
  (type $ft (func))
  (type $st (struct))
  (type $at (array i8))

  (table 10 anyref)

  (elem declare func $f)
  (func $f)

  (func (export "init") (param $x externref)
    (table.set (i32.const 0) (ref.null any))
    (table.set (i32.const 1) (ref.i31 (i32.const 7)))
    (table.set (i32.const 2) (struct.new_default $st))
    (table.set (i32.const 3) (array.new_default $at (i32.const 0)))
    (table.set (i32.const 4) (any.convert_extern (local.get $x)))
    (table.set (i32.const 5) (ref.null i31))
    (table.set (i32.const 6) (ref.null struct))
    (table.set (i32.const 7) (ref.null none))
  )

  (func (export "ref_cast_non_null") (param $i i32)
    (drop (ref.as_non_null (table.get (local.get $i))))
    (drop (ref.cast (ref null any) (table.get (local.get $i))))
  )
  (func (export "ref_cast_null") (param $i i32)
    (drop (ref.cast anyref (table.get (local.get $i))))
    (drop (ref.cast structref (table.get (local.get $i))))
    (drop (ref.cast arrayref (table.get (local.get $i))))
    (drop (ref.cast i31ref (table.get (local.get $i))))
    (drop (ref.cast nullref (table.get (local.get $i))))
  )
  (func (export "ref_cast_i31") (param $i i32)
    (drop (ref.cast (ref i31) (table.get (local.get $i))))
    (drop (ref.cast i31ref (table.get (local.get $i))))
  )
  (func (export "ref_cast_struct") (param $i i32)
    (drop (ref.cast (ref struct) (table.get (local.get $i))))
    (drop (ref.cast structref (table.get (local.get $i))))
  )
  (func (export "ref_cast_array") (param $i i32)
    (drop (ref.cast (ref array) (table.get (local.get $i))))
    (drop (ref.cast arrayref (table.get (local.get $i))))
  )
)

(invoke "init" (ref.extern 0))

(assert_trap (invoke "ref_cast_non_null" (i32.const 0)) "null reference")
(assert_return (invoke "ref_cast_non_null" (i32.const 1)))
(assert_return (invoke "ref_cast_non_null" (i32.const 2)))
(assert_return (invoke "ref_cast_non_null" (i32.const 3)))
(assert_return (invoke "ref_cast_non_null" (i32.const 4)))
(assert_trap (invoke "ref_cast_non_null" (i32.const 5)) "null reference")
(assert_trap (invoke "ref_cast_non_null" (i32.const 6)) "null reference")
(assert_trap (invoke "ref_cast_non_null" (i32.const 7)) "null reference")

(assert_return (invoke "ref_cast_null" (i32.const 0)))
(assert_trap (invoke "ref_cast_null" (i32.const 1)) "cast failure")
(assert_trap (invoke "ref_cast_null" (i32.const 2)) "cast failure")
(assert_trap (invoke "ref_cast_null" (i32.const 3)) "cast failure")
(assert_trap (invoke "ref_cast_null" (i32.const 4)) "cast failure")
(assert_return (invoke "ref_cast_null" (i32.const 5)))
(assert_return (invoke "ref_cast_null" (i32.const 6)))
(assert_return (invoke "ref_cast_null" (i32.const 7)))

(assert_trap (invoke "ref_cast_i31" (i32.const 0)) "cast failure")
(assert_return (invoke "ref_cast_i31" (i32.const 1)))
(assert_trap (invoke "ref_cast_i31" (i32.const 2)) "cast failure")
(assert_trap (invoke "ref_cast_i31" (i32.const 3)) "cast failure")
(assert_trap (invoke "ref_cast_i31" (i32.const 4)) "cast failure")
(assert_trap (invoke "ref_cast_i31" (i32.const 5)) "cast failure")
(assert_trap (invoke "ref_cast_i31" (i32.const 6)) "cast failure")
(assert_trap (invoke "ref_cast_i31" (i32.const 7)) "cast failure")

(assert_trap (invoke "ref_cast_struct" (i32.const 0)) "cast failure")
(assert_trap (invoke "ref_cast_struct" (i32.const 1)) "cast failure")
(assert_return (invoke "ref_cast_struct" (i32.const 2)))
(assert_trap (invoke "ref_cast_struct" (i32.const 3)) "cast failure")
(assert_trap (invoke "ref_cast_struct" (i32.const 4)) "cast failure")
(assert_trap (invoke "ref_cast_struct" (i32.const 5)) "cast failure")
(assert_trap (invoke "ref_cast_struct" (i32.const 6)) "cast failure")
(assert_trap (invoke "ref_cast_struct" (i32.const 7)) "cast failure")

(assert_trap (invoke "ref_cast_array" (i32.const 0)) "cast failure")
(assert_trap (invoke "ref_cast_array" (i32.const 1)) "cast failure")
(assert_trap (invoke "ref_cast_array" (i32.const 2)) "cast failure")
(assert_return (invoke "ref_cast_array" (i32.const 3)))
(assert_trap (invoke "ref_cast_array" (i32.const 4)) "cast failure")
(assert_trap (invoke "ref_cast_array" (i32.const 5)) "cast failure")
(assert_trap (invoke "ref_cast_array" (i32.const 6)) "cast failure")
(assert_trap (invoke "ref_cast_array" (i32.const 7)) "cast failure")


;; Concrete Types

(module
  (type $t0 (sub (struct)))
  (type $t1 (sub $t0 (struct (field i32))))
  (type $t1' (sub $t0 (struct (field i32))))
  (type $t2 (sub $t1 (struct (field i32 i32))))
  (type $t2' (sub $t1' (struct (field i32 i32))))
  (type $t3 (sub $t0 (struct (field i32 i32))))
  (type $t0' (sub $t0 (struct)))
  (type $t4 (sub $t0' (struct (field i32 i32))))

  (table 20 (ref null struct))

  (func $init
    (table.set (i32.const 0) (struct.new_default $t0))
    (table.set (i32.const 10) (struct.new_default $t0))
    (table.set (i32.const 1) (struct.new_default $t1))
    (table.set (i32.const 11) (struct.new_default $t1'))
    (table.set (i32.const 2) (struct.new_default $t2))
    (table.set (i32.const 12) (struct.new_default $t2'))
    (table.set (i32.const 3) (struct.new_default $t3))
    (table.set (i32.const 4) (struct.new_default $t4))
  )

  (func (export "test-sub")
    (call $init)

    (drop (ref.cast (ref null $t0) (ref.null struct)))
    (drop (ref.cast (ref null $t0) (table.get (i32.const 0))))
    (drop (ref.cast (ref null $t0) (table.get (i32.const 1))))
    (drop (ref.cast (ref null $t0) (table.get (i32.const 2))))
    (drop (ref.cast (ref null $t0) (table.get (i32.const 3))))
    (drop (ref.cast (ref null $t0) (table.get (i32.const 4))))

    (drop (ref.cast (ref null $t0) (ref.null struct)))
    (drop (ref.cast (ref null $t1) (table.get (i32.const 1))))
    (drop (ref.cast (ref null $t1) (table.get (i32.const 2))))

    (drop (ref.cast (ref null $t0) (ref.null struct)))
    (drop (ref.cast (ref null $t2) (table.get (i32.const 2))))

    (drop (ref.cast (ref null $t0) (ref.null struct)))
    (drop (ref.cast (ref null $t3) (table.get (i32.const 3))))

    (drop (ref.cast (ref null $t4) (table.get (i32.const 4))))

    (drop (ref.cast (ref $t0) (table.get (i32.const 0))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 1))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 2))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 3))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 4))))

    (drop (ref.cast (ref $t1) (table.get (i32.const 1))))
    (drop (ref.cast (ref $t1) (table.get (i32.const 2))))

    (drop (ref.cast (ref $t2) (table.get (i32.const 2))))

    (drop (ref.cast (ref $t3) (table.get (i32.const 3))))

    (drop (ref.cast (ref $t4) (table.get (i32.const 4))))
  )

  (func (export "test-canon")
    (call $init)

    (drop (ref.cast (ref $t0) (table.get (i32.const 0))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 1))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 2))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 3))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 4))))

    (drop (ref.cast (ref $t0) (table.get (i32.const 10))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 11))))
    (drop (ref.cast (ref $t0) (table.get (i32.const 12))))

    (drop (ref.cast (ref $t1') (table.get (i32.const 1))))
    (drop (ref.cast (ref $t1') (table.get (i32.const 2))))

    (drop (ref.cast (ref $t1) (table.get (i32.const 11))))
    (drop (ref.cast (ref $t1) (table.get (i32.const 12))))

    (drop (ref.cast (ref $t2') (table.get (i32.const 2))))

    (drop (ref.cast (ref $t2) (table.get (i32.const 12))))
  )
)

(invoke "test-sub")
(invoke "test-canon")


;; Null references from default initialization

(module
  (type $st (struct))
  (type $at (array i8))
  (type $ft (func))

  (table $ts 1 (ref null $st))
  (table $tf 1 (ref null $ft))

  (func (export "cast-default")
    (local $s (ref null $st))
    (local $a (ref null $at))
    (local $f (ref null $ft))
    (local $any anyref)
    (local $func funcref)
    (local $extern externref)
    (drop (ref.cast (ref null $st) (local.get $s)))
    (drop (ref.cast nullref (local.get $s)))
    (drop (ref.cast (ref null $at) (local.get $a)))
    (drop (ref.cast (ref null $ft) (local.get $f)))
    (drop (ref.cast (ref null nofunc) (local.get $f)))
    (drop (ref.cast (ref null $st) (local.get $any)))
    (drop (ref.cast (ref null $ft) (local.get $func)))
    (drop (ref.cast (ref null noextern) (local.get $extern)))
    (drop (ref.cast (ref null $st) (table.get $ts (i32.const 0))))
    (drop (ref.cast (ref null $ft) (table.get $tf (i32.const 0))))
  )

  (func (export "cast-default-struct") (local (ref null $st))
    (drop (ref.cast (ref $st) (local.get 0)))
  )
  (func (export "cast-default-func") (local (ref null $ft))
    (drop (ref.cast (ref $ft) (local.get 0)))
  )
  (func (export "cast-default-any") (local anyref)
    (drop (ref.cast (ref $st) (local.get 0)))
  )
  (func (export "cast-default-table")
    (drop (ref.cast (ref $st) (table.get $ts (i32.const 0))))
  )
)

(assert_return (invoke "cast-default"))
(assert_trap (invoke "cast-default-struct") "cast failure")
(assert_trap (invoke "cast-default-func") "cast failure")
(assert_trap (invoke "cast-default-any") "cast failure")
(assert_trap (invoke "cast-default-table") "cast failure")


;; Validation after unreachable

(module
  (type $t (struct))

  (func (result anyref) (unreachable) (ref.cast anyref))
  (func (result (ref $t)) (unreachable) (ref.cast (ref $t)))
  (func (result (ref func)) (unreachable) (ref.cast (ref func)))
  (func (result externref) (unreachable) (ref.cast externref))
)

(assert_invalid
  (module (func (result anyref) (unreachable) (i32.const 0) (ref.cast anyref)))
  "type mismatch"
)
(assert_invalid
  (module (func (result anyref) (unreachable) (ref.null func) (ref.cast anyref)))
  "type mismatch"
)
(assert_invalid
  (module (func (result (ref any)) (unreachable) (ref.cast anyref)))
  "type mismatch"
)
(assert_invalid
  (module (func (result i32) (unreachable) (ref.cast (ref any)) (i32.eqz)))
  "type mismatch"
)
