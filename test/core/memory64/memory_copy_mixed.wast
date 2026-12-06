;; memory.copy between memories of different address types.
;; The size operand is i64 only if both memories are 64-bit.

;; Valid cases
(module
  (memory $m32 1 1)
  (memory $m64 i64 1 1)
  (data (memory $m32) (i32.const 0) "\01\02\03\04\05\06\07\08")
  (data (memory $m64) (i64.const 0) "\a1\a2\a3\a4\a5\a6\a7\a8")

  (func (export "copy_32to64") (param i64 i32 i32)
    (memory.copy $m64 $m32 (local.get 0) (local.get 1) (local.get 2)))

  (func (export "copy_64to32") (param i32 i64 i32)
    (memory.copy $m32 $m64 (local.get 0) (local.get 1) (local.get 2)))

  (func (export "load8_u_32") (param i32) (result i32)
    (i32.load8_u $m32 (local.get 0)))

  (func (export "load8_u_64") (param i64) (result i32)
    (i32.load8_u $m64 (local.get 0)))
)

;; 32-bit into 64-bit
(assert_return (invoke "copy_32to64" (i64.const 100) (i32.const 2) (i32.const 3)))
(assert_return (invoke "load8_u_64" (i64.const 99)) (i32.const 0))
(assert_return (invoke "load8_u_64" (i64.const 100)) (i32.const 0x03))
(assert_return (invoke "load8_u_64" (i64.const 101)) (i32.const 0x04))
(assert_return (invoke "load8_u_64" (i64.const 102)) (i32.const 0x05))
(assert_return (invoke "load8_u_64" (i64.const 103)) (i32.const 0))

;; 64-bit into 32-bit
(assert_return (invoke "copy_64to32" (i32.const 200) (i64.const 5) (i32.const 3)))
(assert_return (invoke "load8_u_32" (i32.const 199)) (i32.const 0))
(assert_return (invoke "load8_u_32" (i32.const 200)) (i32.const 0xa6))
(assert_return (invoke "load8_u_32" (i32.const 201)) (i32.const 0xa7))
(assert_return (invoke "load8_u_32" (i32.const 202)) (i32.const 0xa8))
(assert_return (invoke "load8_u_32" (i32.const 203)) (i32.const 0))

;; Copies up to the end of each memory
(assert_return (invoke "copy_32to64" (i64.const 0xfffc) (i32.const 0) (i32.const 4)))
(assert_return (invoke "load8_u_64" (i64.const 0xfffc)) (i32.const 0x01))
(assert_return (invoke "load8_u_64" (i64.const 0xffff)) (i32.const 0x04))
(assert_return (invoke "copy_64to32" (i32.const 0xfffc) (i64.const 0) (i32.const 4)))
(assert_return (invoke "load8_u_32" (i32.const 0xfffc)) (i32.const 0xa1))
(assert_return (invoke "load8_u_32" (i32.const 0xffff)) (i32.const 0xa4))

;; Zero-length copies at the end of each memory
(assert_return (invoke "copy_32to64" (i64.const 0x10000) (i32.const 0x10000) (i32.const 0)))
(assert_return (invoke "copy_64to32" (i32.const 0x10000) (i64.const 0x10000) (i32.const 0)))

;; Out of bounds, in the 64-bit memory
(assert_trap (invoke "copy_32to64" (i64.const 0xfffd) (i32.const 0) (i32.const 4))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0) (i64.const 0xfffd) (i32.const 4))
  "out of bounds memory access")
(assert_trap (invoke "copy_32to64" (i64.const 0x1_0000_0000) (i32.const 0) (i32.const 0))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0) (i64.const 0x1_0000_0000) (i32.const 1))
  "out of bounds memory access")
(assert_trap (invoke "copy_32to64" (i64.const 0xffff_ffff_ffff_ffff) (i32.const 0) (i32.const 1))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0) (i64.const 0xffff_ffff_ffff_ffff) (i32.const 1))
  "out of bounds memory access")

;; Out of bounds, in the 32-bit memory
(assert_trap (invoke "copy_32to64" (i64.const 0) (i32.const 0xfffd) (i32.const 4))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0xfffd) (i64.const 0) (i32.const 4))
  "out of bounds memory access")
(assert_trap (invoke "copy_32to64" (i64.const 0) (i32.const 0x10001) (i32.const 0))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0x10001) (i64.const 0) (i32.const 0))
  "out of bounds memory access")

;; Out of bounds, by size
(assert_trap (invoke "copy_32to64" (i64.const 0) (i32.const 0) (i32.const 0xffff_ffff))
  "out of bounds memory access")
(assert_trap (invoke "copy_64to32" (i32.const 0) (i64.const 0) (i32.const 0xffff_ffff))
  "out of bounds memory access")

;; Nothing was written by the trapping copies
(assert_return (invoke "load8_u_64" (i64.const 0)) (i32.const 0xa1))
(assert_return (invoke "load8_u_64" (i64.const 0xfffc)) (i32.const 0x01))
(assert_return (invoke "load8_u_32" (i32.const 0)) (i32.const 0x01))
(assert_return (invoke "load8_u_32" (i32.const 0xfffc)) (i32.const 0xa1))

;; Invalid cases
(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_size_arg")
    (memory.copy $m32 $m64 (i32.const 13) (i64.const 2) (i64.const 3)))
  )
  "type mismatch"
)

(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_size_arg")
    (memory.copy $m64 $m32 (i64.const 13) (i32.const 2) (i64.const 3)))
  )
  "type mismatch"
)

(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_src_idx")
    (memory.copy $m32 $m64 (i32.const 13) (i32.const 2) (i32.const 3)))
  )
  "type mismatch"
)

(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_src_idx")
    (memory.copy $m64 $m32 (i64.const 13) (i64.const 2) (i32.const 3)))
  )
  "type mismatch"
)

(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_dst_idx")
    (memory.copy $m32 $m64 (i64.const 13) (i64.const 2) (i32.const 3)))
  )
  "type mismatch"
)

(assert_invalid (module
  (memory $m32 1)
  (memory $m64 i64 1)

  (func (export "bad_dst_idx")
    (memory.copy $m64 $m32 (i32.const 13) (i32.const 2) (i32.const 3)))
  )
  "type mismatch"
)
