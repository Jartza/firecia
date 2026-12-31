; SPDX-License-Identifier: GPL-2.0-or-later
; Copyright (C) 2026 Jari Tulilahti / Firebay refurb
;
; fbresult.asm -- RESULT: the record of a chain run on one screen.
;
; The last program of the Firebay CIA test chain (fbchain.asm); also
; LOAD"RESULT",8 + RUN by hand after a crash and reset: the record is in
; RAM at KBASE and survives a reset (not a power cycle).
;
; One entry per test, two columns, on a black screen: the name, then
; "pass" / "fail" for a test that ran once, "skip" for one that could
; not run, or the passes and errors of a counting test; in light green
; (passed), light red (failed) or yellow (skipped).  Top line, white:
; tests run and failed; second line: how many were skipped.  Border
; light red when something failed; yellow when the record is short or a
; test was skipped (the REU tests without an REU; on the CIA disk the
; programs a new CIA type fails by design, when one is fitted); light
; green when the run is complete and everything passed.
;
; Build:  acme -f cbm -o result.prg fbresult.asm
;   -DHUNG=1  the VICE sets' disks: a program that never ended reads
;             "hung", in light red, and counts as failed

!cpu 6510
!source "fbchain.inc"

SCREEN  = $0400
COLOR   = $d800
ROWS    = 22                    ; entries per column, from screen row 2

sptr    = $fb                   ; 2
cptr    = $fd                   ; 2
nptr    = $22                   ; 2
i       = $24
fails   = $25
yy      = $26
skips   = $27

        * = $0801
        !word basend, 10
        !byte $9e
        !text "2061"
        !byte 0
basend  !word 0

        * = $080d
start   lda #0
        sta K_TOKEN             ; the chain ends here
        sta $d021               ; black screen and border, white text
        sta $d020
        lda #1
        sta $0286
        jsr $e544               ; clear the screen
        ldx #0                  ; colour RAM white: the second KERNAL
        lda #1                  ; revision's clear fills it with the
-       sta $d800,x             ; background colour
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        lda K_MAGIC
        cmp #'F'
        bne norec
        lda K_MAGIC+1
        cmp #'B'
        beq +
norec   ldx #0
-       lda t_norec,x
        beq ++
        sta SCREEN,x
        inx
        bne -
++      rts
+       lda #0
        sta i
        sta fails
        sta skips
e_lp    lda i
        cmp K_NREC
        bcc +
        jmp e_done
+       ; screen position: row 2 + i (mod ROWS), column 0 or 20
        ldx #0
        cmp #ROWS
        bcc +
        sbc #ROWS
        ldx #20
+       tay                     ; Y = row, X = column
        txa
        clc
        adc #<(SCREEN + 80)
        sta sptr
        lda #>(SCREEN + 80)
        adc #0
        sta sptr+1
        cpy #0
        beq ++
-       clc
        lda sptr
        adc #40
        sta sptr
        bcc +
        inc sptr+1
+       dey
        bne -
++      lda sptr
        sta cptr
        lda sptr+1
        clc
        adc #>(COLOR - SCREEN)
        sta cptr+1
        ; the record: name number, status, passes, errors
        lda i
        asl
        sta yy
        asl
        clc
        adc yy
        clc
        adc K_RECS
        sta nptr
        lda K_RECS+1
        adc #0
        sta nptr+1
        ldy #5
-       lda (nptr),y
        sta rec,y
        dey
        bpl -
        ; colour by status
        ldx rec+1
        lda stcol,x
        ldy #19
-       sta (cptr),y
        dey
        bpl -
        lda rec+1
        cmp #1
        bne +
        inc fails
+       cmp #2
        bne +
        inc skips
+
!ifdef HUNG {
        cmp #3
        bne +
        inc fails
+
}
        ; the name: K_NAMES + number * NAMELEN + 1, 10 characters
        lda K_NAMES
        sta nptr
        lda K_NAMES+1
        sta nptr+1
        ldx rec
        beq ++
-       clc
        lda nptr
        adc #NAMELEN
        sta nptr
        bcc +
        inc nptr+1
+       dex
        bne -
++      ldy #1
-       lda (nptr),y
        and #$3f                ; PETSCII upper case / digits -> screen code
        dey
        sta (sptr),y
        iny
        iny
        cpy #11
        bne -
        ; a test that was skipped, or ran once: a word; else the counts
        ldx #8                  ; "skip"
        lda rec+1
        cmp #2
        beq word
!ifdef HUNG {
        ldx #12                 ; "hung"
        cmp #3
        beq word
}
        lda rec+3
        bne counts
        lda rec+2
        cmp #1
        bne counts
        ldx #0                  ; "pass"
        lda rec+1
        beq word
        ldx #4                  ; "fail"
word    ldy #11
-       lda t_words,x
        sta (sptr),y
        inx
        iny
        cpy #15
        bne -
        beq e_next
counts  ldy #11
        lda rec+3
        jsr hex
        lda rec+2
        jsr hex
        iny
        lda rec+5
        jsr hex
        lda rec+4
        jsr hex
e_next  inc i
        jmp e_lp

e_done  ; top line: the disk's title, "nn run  nn failed"
        lda K_TITLE
        sta nptr
        lda K_TITLE+1
        sta nptr+1
        ldy #15
-       lda (nptr),y
        and #$3f
        sta SCREEN,y
        dey
        bpl -
        ldx #0
-       lda t_title,x
        beq +
        sta SCREEN+16,x
        inx
        bne -
+       lda #<SCREEN
        sta sptr
        lda #>SCREEN
        sta sptr+1
        ldy #18
        lda K_NREC              ; run: the records but the skipped ones
        sec
        sbc skips
        jsr dec2
        ldy #26
        lda fails
        jsr dec2
        lda skips               ; second line: how many were skipped
        beq sk_none
        ldx #0
sk_lp   lda t_skip,x
        beq sk_num
        sta SCREEN+43,x
        inx
        bne sk_lp
sk_num  ldy #40
        lda skips
        jsr dec2
sk_none
        ; border: light red on a failure; yellow when the record is short
        ; or a test was skipped; else light green
        ldx #10
        lda fails
        bne b_set
        ldx #7
        lda skips
        bne b_set
        lda K_NREC
        cmp K_EXPECT
        beq +
        ldx #0
-       lda t_short,x
        beq ++
        sta SCREEN+40,x
        inx
        bne -
++      ldx #7
        bne b_set
+       ldx #13
b_set   stx $d020
-       jsr $ffe4               ; the screen stays until a key
        beq -
        clc
        ldx #0
        ldy #0
        jsr $fff0
        rts

; A -> two screen-code hex digits at (sptr),Y; Y += 2
hex     pha
        lsr
        lsr
        lsr
        lsr
        jsr nyb
        pla
        and #$0f
nyb     cmp #10
        bcc +
        sbc #9
        sta (sptr),y
        iny
        rts
+       ora #$30
        sta (sptr),y
        iny
        rts

; A (0-99) -> two decimal digits at (sptr),Y
dec2    ldx #$30
-       cmp #10
        bcc +
        sbc #10
        inx
        bne -
+       pha
        txa
        sta (sptr),y
        iny
        pla
        ora #$30
        sta (sptr),y
        rts

rec     !fill 6, 0
!ifdef HUNG {
stcol   !byte 13, 10, 7, 10     ; as below, hung light red
} else {
stcol   !byte 13, 10, 7, 7      ; passed light green, failed light red,
}                               ; skipped yellow
t_words !scr "passfailskip"
!ifdef HUNG {
        !scr "hung"
}
;             columns 16 on: the counts go to 18 and 26
t_title !scr "     run     failed", 0
t_short !scr "the run is not complete", 0
t_skip  !scr "skipped: not for this machine", 0
t_norec !scr "no record: run start first", 0
