;; Test that legacy exception handling cannot be mixed with the compact import section in the same module.

;; Auxiliary module to import from.
(module
  (func (export "f"))
)
(register "m")


;; Compact imports are allowed with shared `tag` and `throw` when legacy EH is not used.

;; Compact encoding 1 (0x7F) + tag + throw
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
  "\02\0a\01"                ;; Import section: 1 group
  "\01m" "\00\7f"            ;;   "m" "" + 0x7f (compact encoding 1)
  "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
  "\03\02\01\00"             ;; Function section: func 1 (type 0)
  "\0d\03\01\00\00"          ;; Tag section: tag 0 (attribute 0, type 0)
  "\0a\06\01"                ;; Code section: 1 func
  "\04\00"                   ;;   len 4, 0 locals
  "\08\00"                   ;;   throw 0
  "\0b"                      ;;   end
)

;; Compact encoding 2 (0x7E) + tag + throw
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
  "\02\0a\01"                ;; Import section: 1 group
  "\01m" "\00\7e"            ;;   "m" "" + 0x7e (compact encoding 2)
  "\00\00"                   ;;   (func (type 0))
  "\01" "\01f"               ;;   1 item: "f"
  "\03\02\01\00"             ;; Function section: func 1 (type 0)
  "\0d\03\01\00\00"          ;; Tag section: tag 0 (attribute 0, type 0)
  "\0a\06\01"                ;; Code section: 1 func
  "\04\00"                   ;;   len 4, 0 locals
  "\08\00"                   ;;   throw 0
  "\0b"                      ;;   end
)

;; Standard (non-compact) import + legacy try
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
  "\02\07\01"                ;; Import section: 1 import
  "\01m" "\01f" "\00\00"     ;;   "m" "f" (func (type 0))
  "\03\02\01\00"             ;; Function section: func 1 (type 0)
  "\0a\07\01"                ;; Code section: 1 func
  "\05\00"                   ;;   len 5, 0 locals
  "\06\40\0b"                ;;   try void end
  "\0b"                      ;;   end
)


;; Compact encoding 1 (0x7F) + legacy exception handling

;; 1 item + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0 items + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\06\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\00"                      ;;   0 items
    "\03\02\01\00"             ;; Function section: func 0 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0x7F + try-catch
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0d\03\01\00\00"          ;; Tag section: tag 0 (attribute 0, type 0)
    "\0a\09\01"                ;; Code section: 1 func
    "\07\00"                   ;;   len 7, 0 locals
    "\06\40\07\00\0b"          ;;   try void catch 0 end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0x7F + try-catch_all-rethrow
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0a\0a\01"                ;; Code section: 1 func
    "\08\00"                   ;;   len 8, 0 locals
    "\06\40\19\09\00\0b"       ;;   try void catch_all rethrow 0 end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0x7F + try-delegate
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0a\08\01"                ;; Code section: 1 func
    "\06\00"                   ;;   len 6, 0 locals
    "\06\40\18\00"             ;;   try void delegate 0
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0x7F + unreachable legacy try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0a\08\01"                ;; Code section: 1 func
    "\06\00"                   ;;   len 6, 0 locals
    "\00\06\40\0b"             ;;   unreachable try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0x7F + legacy try in second function
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\03\02\00\00"          ;; Function section: funcs 1, 2 (type 0)
    "\0a\0a\02"                ;; Code section: 2 funcs
    "\02\00\0b"                ;;   func 1: len 2, 0 locals, end
    "\05\00\06\40\0b\0b"       ;;   func 2: len 5, 0 locals, try void end, end
  )
  "legacy exception handling"
)

;; Mixed normal import + 0x7F + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\10\02"                ;; Import section: 2 entries
    "\01m" "\01f" "\00\00"     ;;   "m" "f" (func (type 0))
    "\01m" "\00\7f"            ;;   "m" "" + 0x7f
    "\01" "\01f" "\00\00"      ;;   1 item: "f" (func (type 0))
    "\03\02\01\00"             ;; Function section: func 2 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)


;; Compact encoding 2 (0x7E) + legacy exception handling

;; 1 item + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\0a\01"                ;; Import section: 1 group
    "\01m" "\00\7e"            ;;   "m" "" + 0x7e
    "\00\00"                   ;;   (func (type 0))
    "\01" "\01f"               ;;   1 item: "f"
    "\03\02\01\00"             ;; Function section: func 1 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; 0 items + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\08\01"                ;; Import section: 1 group
    "\01m" "\00\7e"            ;;   "m" "" + 0x7e
    "\00\00"                   ;;   (func (type 0))
    "\00"                      ;;   0 items
    "\03\02\01\00"             ;; Function section: func 0 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)

;; Mixed normal import + 0x7E + catchless try
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section: type 0 = func () -> ()
    "\02\10\02"                ;; Import section: 2 entries
    "\01m" "\01f" "\00\00"     ;;   "m" "f" (func (type 0))
    "\01m" "\00\7e"            ;;   "m" "" + 0x7e
    "\00\00"                   ;;   (func (type 0))
    "\01" "\01f"               ;;   1 item: "f"
    "\03\02\01\00"             ;; Function section: func 2 (type 0)
    "\0a\07\01"                ;; Code section: 1 func
    "\05\00"                   ;;   len 5, 0 locals
    "\06\40\0b"                ;;   try void end
    "\0b"                      ;;   end
  )
  "legacy exception handling"
)
