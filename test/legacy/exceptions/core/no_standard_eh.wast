;; Test that legacy exception handling cannot be mixed with standard exception handling in the same module.

;; Shared `tag` and `throw` are allowed with legacy exception handling only.

(module
  (tag $e)
  (func (export "legacy-only") (result i32)
    try (result i32)
      throw $e
    catch $e
      i32.const 1
    end
  )
)
(assert_return (invoke "legacy-only") (i32.const 1))

;; Shared `tag` and `throw` are allowed with standard exception handling only.

(module
  (tag $e)
  (func (export "standard-only") (result i32)
    (block $h (result exnref)
      (try_table (catch_ref $e $h)
        (throw $e)
      )
      (return (i32.const 0))
    )
    (drop)
    (i32.const 1)
  )
  (func (export "standard-rethrow")
    (block $h (result exnref)
      (try_table (catch_ref $e $h)
        (throw $e)
      )
      (return)
    )
    (throw_ref)
  )
  (func (export "nullexnref-user") (result i32)
    (ref.is_null (ref.null noexn))
  )
)
(assert_return (invoke "standard-only") (i32.const 1))
(assert_exception (invoke "standard-rethrow"))
(assert_return (invoke "nullexnref-user") (i32.const 1))

;; Legacy and standard exception handling may still interoperate across modules.

(module
  (tag $e (export "e"))
  (func $throw (export "throw")
    (throw $e)
  )
  (func (export "catch-legacy") (result i32)
    try (result i32)
      call $throw
      i32.const 0
    catch $e
      i32.const 1
    end
  )
)
(register "legacy")
(assert_return (invoke "catch-legacy") (i32.const 1))

(module
  (tag $e (import "legacy" "e"))
  (func $throw (import "legacy" "throw"))
  (func (export "catch-standard") (result i32)
    (block $h
      (try_table (catch $e $h)
        (call $throw)
      )
      (return (i32.const 0))
    )
    (i32.const 1)
  )
  (func (export "rethrow-standard")
    (block $h (result exnref)
      (try_table (catch_ref $e $h)
        (call $throw)
      )
      (return)
    )
    (throw_ref)
  )
)
(assert_return (invoke "catch-standard") (i32.const 1))
(assert_exception (invoke "rethrow-standard"))
(register "standard")

(module
  (tag $e (import "legacy" "e"))
  (func $rethrow-standard (import "standard" "rethrow-standard"))
  (func (export "catch-rethrown") (result i32)
    try (result i32)
      call $rethrow-standard
      i32.const 0
    catch $e
      i32.const 2
    end
  )
)
(assert_return (invoke "catch-rethrown") (i32.const 2))


;; Legacy exception handling + try_table

(assert_invalid
  (module
    (func
      try
      end
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try_table
      end
      try
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try end)
    (func try_table end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try_table end)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (tag $e)
    (func
      try
      catch $e
      end
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      catch_all
      end
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      catch_all
        rethrow 0
      end
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      delegate 0
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (tag $e)
    (func
      try
      end
      block $h
        try_table (catch $e $h)
        end
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      block $h
        try_table (catch_all $h)
        end
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try_table
        try
        end
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
        try_table
        end
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      unreachable
      try
      end
    )
    (func
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
    )
    (func
      unreachable
      try_table
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      unreachable
      try
      end
      try_table
      end
    )
  )
  "legacy exception handling"
)


;; Legacy exception handling + throw_ref

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      throw_ref
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      unreachable
      throw_ref
      try
      end
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try end)
    (func unreachable throw_ref)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func unreachable throw_ref)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try delegate 0)
    (func unreachable throw_ref)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      catch_all
        rethrow 0
      end
    )
    (func unreachable throw_ref)
  )
  "legacy exception handling"
)


;; Legacy exception handling + exn and noexn abstract heap types in type definitions

(assert_invalid
  (module
    (type (func (param exnref)))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (type (func (result nullexnref)))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (type (func (param (ref exn))))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (type (func (param (ref noexn))))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (type (struct (field exnref)))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (type (array nullexnref))
    (func try end)
  )
  "legacy exception handling"
)


;; Legacy exception handling + exn and noexn in imports

(assert_invalid
  (module
    (import "m" "f" (func (param exnref)))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (import "m" "g" (global exnref))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (import "m" "g" (global nullexnref))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (import "m" "t" (table 0 exnref))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (import "m" "e" (tag (param exnref)))
    (func try end)
  )
  "legacy exception handling"
)


;; Legacy exception handling + exn and noexn in module definitions

(assert_invalid
  (module
    (tag (param exnref))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (tag (param nullexnref))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (global exnref (ref.null exn))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (global nullexnref (ref.null noexn))
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (table 0 exnref)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (table 0 nullexnref)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (elem exnref)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (elem nullexnref)
    (func try end)
  )
  "legacy exception handling"
)


;; Legacy exception handling + exn and noexn in function signatures, locals, and blocks

(assert_invalid
  (module
    (func (param exnref) try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func (param nullexnref) try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func (result exnref)
      try
      end
      unreachable
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func (local exnref) try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func (local nullexnref) try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try (result exnref)
        unreachable
      end
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      block (result exnref)
        unreachable
      end
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      block (result nullexnref)
        unreachable
      end
      drop
    )
  )
  "legacy exception handling"
)


;; Legacy exception handling + instructions with exn and noexn immediates

(assert_invalid
  (module
    (func
      try
      end
      ref.null exn
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      ref.null noexn
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      select (result exnref)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      select (result nullexnref)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.test (ref exn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.test (ref null exn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.test (ref noexn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.test (ref null noexn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.cast (ref exn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      end
      unreachable
      ref.cast (ref noexn)
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func ref.null exn drop)
    (func try end)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try end)
    (func ref.null exn drop)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try end)
    (func unreachable ref.null noexn drop)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try delegate 0)
    (func ref.null exn drop)
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      catch_all
        rethrow 0
      end
    )
    (func ref.null noexn drop)
  )
  "legacy exception handling"
)
