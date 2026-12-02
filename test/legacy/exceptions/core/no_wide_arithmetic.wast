;; Test that legacy exception handling cannot be mixed with wide arithmetic in the same module.

;; Shared `tag` and `throw` are allowed with wide arithmetic when legacy EH is not used.

(module
  (tag $e (param i64 i64))
  (func (export "add128") (param i64 i64 i64 i64) (result i64 i64)
    local.get 0
    local.get 1
    local.get 2
    local.get 3
    i64.add128
  )
  (func (export "sub128") (param i64 i64 i64 i64) (result i64 i64)
    local.get 0
    local.get 1
    local.get 2
    local.get 3
    i64.sub128
  )
  (func (export "mul_wide_s") (param i64 i64) (result i64 i64)
    local.get 0
    local.get 1
    i64.mul_wide_s
  )
  (func (export "mul_wide_u") (param i64 i64) (result i64 i64)
    local.get 0
    local.get 1
    i64.mul_wide_u
  )
  (func (export "throw-sum") (param i64 i64 i64 i64)
    local.get 0
    local.get 1
    local.get 2
    local.get 3
    i64.add128
    throw $e
  )
)
(assert_return (invoke "add128" (i64.const 1) (i64.const 0) (i64.const -1) (i64.const 0)) (i64.const 0) (i64.const 1))
(assert_return (invoke "sub128" (i64.const 0) (i64.const 0) (i64.const 1) (i64.const 0)) (i64.const -1) (i64.const -1))
(assert_return (invoke "mul_wide_s" (i64.const -2) (i64.const 3)) (i64.const -6) (i64.const -1))
(assert_return (invoke "mul_wide_u" (i64.const -1) (i64.const 2)) (i64.const -2) (i64.const 1))
(assert_exception (invoke "throw-sum" (i64.const 1) (i64.const 2) (i64.const 3) (i64.const 4)))

;; Legacy exception handling and wide arithmetic may still coexist and interact across separate modules.

(module
  (func (export "add128") (param i64 i64 i64 i64) (result i64 i64)
    local.get 0
    local.get 1
    local.get 2
    local.get 3
    i64.add128
  )
)
(register "wide")

(module
  (func $add128 (import "wide" "add128") (param i64 i64 i64 i64) (result i64 i64))
  (tag $e (param i64 i64))

  (func (export "throw-wide-add") (param i64 i64 i64 i64) (result i64 i64)
    try (result i64 i64)
      local.get 0
      local.get 1
      local.get 2
      local.get 3
      call $add128
      throw $e
    catch $e
    end
  )
)
(assert_return (invoke "throw-wide-add" (i64.const 1) (i64.const 0) (i64.const -1) (i64.const 0)) (i64.const 0) (i64.const 1))


;; Catchless try + each wide arithmetic instruction

(assert_invalid
  (module
    (func
      try
      end
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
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
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.sub128
      drop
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
      i64.const 0
      i64.const 0
      i64.mul_wide_s
      drop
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
      i64.const 0
      i64.const 0
      i64.mul_wide_u
      drop
      drop
    )
  )
  "legacy exception handling"
)


;; try-catch, try-catch_all-rethrow, try-delegate + wide arithmetic

(assert_invalid
  (module
    (tag $e)
    (func
      try
      catch $e
      end
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
      drop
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
      i64.const 0
      i64.const 0
      i64.mul_wide_u
      drop
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      try
      delegate 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.sub128
      drop
      drop
    )
  )
  "legacy exception handling"
)


;; Different functions in both orders

(assert_invalid
  (module
    (func try end)
    (func
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
      drop
    )
    (func try end)
  )
  "legacy exception handling"
)


;; Nested inside try / catch / catch_all bodies

(assert_invalid
  (module
    (tag $e)
    (func
      try
        i64.const 0
        i64.const 0
        i64.const 0
        i64.const 0
        i64.add128
        drop
        drop
      catch $e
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
      catch $e
        i64.const 0
        i64.const 0
        i64.mul_wide_s
        drop
        drop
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
        i64.const 0
        i64.const 0
        i64.const 0
        i64.const 0
        i64.sub128
        drop
        drop
      end
    )
  )
  "legacy exception handling"
)


;; Unreachable code combinations

(assert_invalid
  (module
    (func
      unreachable
      try
      end
    )
    (func
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
      drop
    )
  )
  "legacy exception handling"
)

(assert_invalid
  (module
    (func try end)
    (func
      unreachable
      i64.const 0
      i64.const 0
      i64.const 0
      i64.const 0
      i64.add128
      drop
      drop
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
      i64.const 0
      i64.const 0
      i64.mul_wide_u
      drop
      drop
    )
  )
  "legacy exception handling"
)
