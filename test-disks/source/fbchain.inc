; SPDX-License-Identifier: GPL-2.0-or-later
; Copyright (C) 2026 Jari Tulilahti / Firebay refurb
;
; fbchain.inc -- the chain loader's fixed addresses (fbchain.asm).
;
; The loader lives at KBASE while a chain run is on (START puts it
; there).  A test that ends fills RES_* and jumps to K_DONE; the loader
; records the result, shows green for 3 s (or red until a key), then
; loads and runs the next program of its list.  A test checks K_TOKEN
; and K_MAGIC first, so that it behaves as before when it is loaded by
; hand.  K_TOKEN is in page 2, which a reset clears; RESULT clears it at
; the end of a run.  Pages KBASE .. KBASE + $3FF must be left alone by
; every program of the chain.

KBASE    = $cc00
K_DONE   = KBASE                ; jmp: the test ended, RES_* filled
K_REC    = KBASE + 3            ; jsr: record RES_* only (more to come)
K_NEXT   = KBASE + 6            ; jmp: load and run program number K_SEQ
K_MAGIC  = KBASE + 9            ; "FB"
K_SEQ    = KBASE + 11           ; the running program's number
K_NREC   = KBASE + 12           ; records so far
RES_NAME = KBASE + 13           ; 0 = the running program's name, else a
                                ; name number + 1
RES_ST   = KBASE + 14           ; 0 passed, 1 failed, 2 skipped, 3 hung (no
                                ; end: the VICE sets, fbchain.asm)
RES_PASS = KBASE + 15           ; 2 bytes, as the test counts (BCD)
RES_ERR  = KBASE + 17           ; 2 bytes
K_EXPECT = KBASE + 19           ; records of a complete run
K_NAMES  = KBASE + 20           ; 2: the name table (NAMELEN bytes each:
                                ; length, 10 characters)
K_RECS   = KBASE + 22           ; 2: the records (RECLEN bytes each: name
                                ; number, status, passes, errors)
K_TITLE  = KBASE + 24           ; 2: the disk's title, 16 characters
K_VRES   = KBASE + $3ef         ; the VICE set's loader only: a test's
                                ; verdict in Y (+0), A (+1) or X (+2):
                                ; 0 passed, else failed
VTAB     = $c100                ; the VICE sets only: the list of programs
VTABLEN  = $300                 ; and its record, too long for the loader's
                                ; four pages (START puts them here); the
                                ; VICE sets' programs leave these pages
                                ; alone too ($C000 / $C001 one writes; page
                                ; $CB holds a zero page, vice_chain.py)
K_TOKEN  = $02a7                ; TOKEN while a chain run is on
TOKEN    = $fb
; The chained disks' colours: black screen and white text (the loader
; sets them before every program), a verdict in light green or light
; red: every one of them reads on a composite display.
C_OK     = 13
C_BAD    = 10
RECLEN   = 6
NAMELEN  = 11

; Branch to .none unless the chain loader is in memory and a run is on.
!macro chain_armed .none {
        lda K_TOKEN
        cmp #TOKEN
        bne .none
        lda K_MAGIC
        cmp #'F'
        bne .none
        lda K_MAGIC+1
        cmp #'B'
        bne .none
}

; The end of a chained test: passes from .pass (2 bytes), errors from
; .err (2 bytes), status failed when A is not 0, else passed.  Does not
; return.  (After +chain_armed.)
!macro chain_done .pass, .err {
        cmp #0
        beq +
        lda #1
+       sta RES_ST
        lda .pass
        sta RES_PASS
        lda .pass+1
        sta RES_PASS+1
        lda .err
        sta RES_ERR
        lda .err+1
        sta RES_ERR+1
        lda #0
        sta RES_NAME
        jmp K_DONE
}

; The end of a chained test that could not run (status skipped).
!macro chain_skip {
        lda #2
        sta RES_ST
        lda #0
        sta RES_PASS
        sta RES_PASS+1
        sta RES_ERR
        sta RES_ERR+1
        sta RES_NAME
        jmp K_DONE
}
