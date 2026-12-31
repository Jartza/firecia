; SPDX-License-Identifier: GPL-2.0-or-later
; Copyright (C) 2026 Jari Tulilahti / Firebay refurb
;
; fbchain.asm -- START: the chain loader of the Firebay test disks.
;
; LOAD"*",8,1 + RUN puts the loader at KBASE (fbchain.inc), clears the
; record and loads the first test.  Every test of the chain ends by
; jumping to the loader, which
;   - records the test's passes, errors and status,
;   - puts the machine back in the KERNAL's state (vectors, CIAs, VIC),
;   - shows a light green border for 3 s when the test passed (yellow
;     when it was skipped), or a light red border until a key is pressed
;     when it failed; the screen goes black with white text, so that
;     every colour reads on a composite display,
;   - loads and runs the next program of the list below.
; The last program is RESULT, which prints the whole record on one
; screen.  The record stays in RAM through a reset: after a crash,
; LOAD"RESULT",8 shows how far the run got.
;
; A VICE program that never ends (it waits for something the fitted chip
; does not do) is recorded as hung and the chain goes on:
;   - RESTORE, where the program leaves the NMI to the KERNAL or
;     vice_chain.py gave its handler a way out;
;   - else a reset and SYS52224 (KBASE): the loader and the record stay
;     in RAM, and k_next has set the status to hung before the program
;     started, so K_DONE records just that.
;
; START also tells a PAL machine from an NTSC one (the number of raster
; lines).  On NTSC the REU disk runs its tests' NTSC builds (names
; ending in -N), and a program made for PAL only is skipped (k_skip,
; bit 2).
;
; Build:  acme -I <this directory> -f cbm -o start.prg fbchain.asm
;   -DREU=1   the REU disk's lists (firebay_reu_test.d64): the PAL
;             builds and the NTSC ones
;   -DVICE=1  the VICE programs for timers, interrupts and port B
;             (firebay_vice_test.d64)
;   -DVICE=1 -DSDR=1  the VICE cia-sdr-icr programs' list
;             (firebay_sdr_test.d64): the same loader as the VICE set's,
;             its own list, title and start screen
;   -DVICE=1 -DVICE2=1  the VICE programs for the TOD clock and the
;             serial port (firebay_vice2_test.d64)

!cpu 6510
!source "fbchain.inc"

!ifndef VICE {
!ifndef REU {
CIADISK = 1
}
}
!ifdef VICE {
!ifndef SDR {
!ifdef VICE2 {
N_SPDISK = 1                    ; the disk with the cia-sp-test programs
} else {
BCDISK  = 1                     ; the disk with BCOUNTSA
}
}
}
!ifdef CIADISK {
SKIPS   = 1                     ; a program that a new CIA fails by design,
}                               ; or one made for PAL only, is skipped
!ifdef VICE {
!ifndef SDR {
SKIPS   = 1                     ; programs timed in PAL frames
}
}

; a program's name: its length, 10 characters
!macro name .s {
        !byte .e - .b
.b      !text .s
.e      !fill 10 - (.e - .b), $20
}

CHROUT  = $ffd2
PLOT    = $fff0
GETIN   = $ffe4
SETNAM  = $ffbd
SETLFS  = $ffba
LOAD    = $ffd5

        * = $0801
        !word basend, 10
        !byte $9e
        !text "2061"
        !byte 0
basend  !word 0

        * = $080d
start   ldx #0
-       lda kimg,x
        sta KBASE,x
        lda kimg+$100,x
        sta KBASE+$100,x
        lda kimg+$200,x
        sta KBASE+$200,x
        lda kimg+$300,x
        sta KBASE+$300,x
        inx
        bne -
!ifdef VICE {
-       lda vimg,x              ; the list and the record (X = 0 here)
        sta VTAB,x
        lda vimg+$100,x
        sta VTAB+$100,x
        lda vimg+$200,x
        sta VTAB+$200,x
        inx
        bne -
!if VTABLEN != $300 { !error "the copy above moves three pages" }
}
        jsr i_types             ; old or new CIA, each socket; PAL or NTSC
!ifdef BCDISK {
        lda k_mach
        and #4
        beq +
        ldx #NAMELEN - 1        ; NTSC: this program has a build of its own
-       lda i_bcn,x
        sta k_names + N_BC * NAMELEN,x
        dex
        bpl -
+
}
!ifdef REU {
        lda k_mach
        and #4
        beq +
        lda #<k_namen           ; NTSC: the -N builds
        sta k_lst
        lda #>k_namen
        sta k_lst + 1
+
}
        lda #0                  ; black screen and border, white text
        sta $d020
        sta $d021
        lda #$05
        jsr CHROUT
        lda #$93
        jsr CHROUT
        ldx #0
-       lda k_title - k_base + kimg,x
        jsr CHROUT
        inx
        cpx #16
        bne -
        lda #<t_start           ; what the disk is and where its programs
        ldy #>t_start           ; come from
        jsr i_print
        lda #<t_cia1            ; the two chips' types
        ldy #>t_cia1
        jsr i_print
        lda i_typ
        jsr i_word
        lda #<t_cia2
        ldy #>t_cia2
        jsr i_print
        lda i_typ + 1
        jsr i_word
        lda k_mach
        and #4
        bne +
        lda #<t_pal
        ldy #>t_pal
        bne ++
+       lda #<t_ntsc
        ldy #>t_ntsc
++      jsr i_print
        lda #<t_tail
        ldy #>t_tail
        jsr i_print
        lda #0                  ; the screen stays for INTRO_S, or until a key
        sta $c6
        ldy #INTRO_S
--      lda $a2
        clc
        adc #60                 ; a second on the jiffy clock
        sta $fb
i_poll  jsr GETIN
        bne +
        lda $a2
        cmp $fb
        bne i_poll
        dey
        bne --
+       jmp K_NEXT

INTRO_S = 30                    ; seconds; the start screen's last line says it

; print the text at A / Y, up to its 0
i_print sta $fb
        sty $fc
        ldy #0
-       lda ($fb),y
        beq +
        jsr CHROUT
        iny
        bne -
        inc $fc
        bne -
+       rts

; print the type that the byte in A stands for
i_word  ldx #t_old - t_types
        cmp #$01
        beq +
        ldx #t_new - t_types
        cmp #$81
        beq +
        ldx #t_unk - t_types
+
-       lda t_types,x
        beq +
        jsr CHROUT
        inx
        bne -
+       rts

; Old or new CIA, for each socket, and PAL or NTSC: i_typ and the
; loader's k_mach.
;
; Timer A runs as a one-shot with its interrupt enabled, and the ICR is
; read a fixed number of cycles after the start, for latch values from
; long to short.  The first read that shows the timer flag (bit 0) is
; the read of the very cycle the flag appears in.  An old CIA (6526)
; raises its interrupt bit (bit 7) one cycle after the flag: that read
; is $01.  A new one (8521) raises it with the flag: $81.  Anything
; else is no CIA this knows.  The sweep runs in the lower border, where
; no badline can stretch it; CIA2's interrupt is the NMI, which ends in
; an RTI here and never falls between the start and the read.
!macro CIATYPE .base, .out {
-       lda $d012
        cmp #252
        bne -
        lda #$7f
        sta .base + $0d
        lda #0
        sta .base + $0e
        sta .base + $05
        lda #$81
        sta .base + $0d
        ldx #15
-       stx .base + $04
        lda .base + $0d
        lda #%00011001          ; force load, one shot, start
        sta .base + $0e
        nop
        nop
        nop
        lda .base + $0d
        lsr
        bcs +
        dex
        cpx #1
        bne -
        lda #$ff                ; the flag never came
+       rol                     ; the byte as it was read, or $ff
        sta .out
        lda #$7f
        sta .base + $0d
        lda #0
        sta .base + $0e
        lda .base + $0d
}

i_types sei
        lda $0318
        pha
        lda $0319
        pha
        lda #<i_rti
        sta $0318
        lda #>i_rti
        sta $0319
        +CIATYPE $dc00, i_typ
        +CIATYPE $dd00, i_typ + 1
        pla
        sta $0319
        pla
        sta $0318
!ifdef VICE {
        jsr kv_boot             ; the first program wants a reset's CIAs
}
        jsr $fda3               ; the KERNAL's CIA set-up again
        ldx #0
        lda i_typ
        cmp #$81
        bne +
        inx                     ; bit 0: CIA1 is a new one
+       lda i_typ + 1
        cmp #$81
        bne +
        inx                     ; bit 1: CIA2 is
        inx
+       jsr i_video
        cmp #$20
        bcs +
        inx                     ; bit 2: an NTSC machine
        inx
        inx
        inx
+       stx k_mach
        cli
        rts
i_rti   rti
i_typ   !byte 0, 0
!ifdef BCDISK {
i_bcn   +name "BCOUNTSA-N"
}

; A = the low byte of the last raster line: $37 on PAL (312 lines,
; also the Drean's), $05 or $06 on NTSC (262 or 263).  Waits for the
; line count to fall: every other change is one line on (or two, past
; a missed line), which leaves A - new negative.  Interrupts are off; X
; and Y are kept.
i_video lda $d012
-       cmp $d012
        beq -
        bmi i_video
        rts

t_types
t_old   !text "OLD TYPE", 0
t_new   !text "NEW TYPE", 0
t_unk   !text "UNKNOWN", 0
t_cia1  !text "CIA1: ", 0
t_cia2  !text "   CIA2: ", 0
t_pal   !text $0d, "MACHINE: PAL", 0
t_ntsc  !text $0d, "MACHINE: NTSC", 0

; No line is 40 characters long: a full line followed by a return would
; leave an empty row.
t_start !text $0d, $0d
!ifdef VICE {
!ifdef SDR {
        !text "16 SERIAL PORT TEST PROGRAMS OF THE", $0d
        !text "VICE EMULATOR'S TEST SUITE, RUN ONE", $0d
        !text "AFTER ANOTHER ON A REAL C64.", $0d, $0d
} else {
!ifdef VICE2 {
        !text "36 TESTS OF THE VICE EMULATOR'S SUITE:", $0d
        !text "THE CIA'S TOD CLOCK AND SERIAL PORT,", $0d
} else {
        !text "35 TESTS OF THE VICE EMULATOR'S SUITE:", $0d
        !text "THE CIA'S TIMERS, INTERRUPTS, PORT B,", $0d
}
        !text "RUN ONE AFTER ANOTHER ON A REAL C64.", $0d, $0d
}
        !text "THE PROGRAMS ARE THE VICE TEAM'S WORK:", $0d
!ifdef BCDISK {
        !text "SEE TESTPROGS/ IN THE VICE SOURCES.", $0d
} else {
        !text "SEE TESTPROGS/CIA IN THE VICE SOURCES.", $0d
}
        !text "THE LOADER THAT CHAINS THEM WAS WRITTEN", $0d
        !text "DURING THE DEVELOPMENT OF FIRECIA.", $0d, $0d
        !text "START THIS DISK AFTER A RESET.", $0d, $0d
}
!ifndef VICE {
!ifdef REU {
        !text "CIA TESTS WITH A RAM EXPANSION UNIT,", $0d
        !text "RUN ONE AFTER ANOTHER ON A REAL C64.", $0d
        !text "THE REU READS AND WRITES CIA REGISTERS", $0d
        !text "ON EVERY CYCLE, WHICH A CPU CANNOT.", $0d, $0d
        !text "THE TESTS WERE WRITTEN DURING THE", $0d
        !text "DEVELOPMENT OF FIRECIA.", $0d, $0d
        !text "NEEDS A 1700, 1764 OR 1750 REU, OR A", $0d
        !text "COMPATIBLE ONE.", $0d, $0d
} else {
        !text "TESTS FOR THE CIA 6526 IN A REAL C64,", $0d
        !text "RUN ONE AFTER ANOTHER (HALF AN HOUR).", $0d, $0d
        !text "MANY COME FROM WOLFGANG LORENZ'S TEST", $0d
        !text "SUITE, CHANGED HERE TO RUN IN LOOPS.", $0d
        !text "THE OTHERS WERE WRITTEN DURING THE", $0d
        !text "DEVELOPMENT OF FIRECIA.", $0d, $0d
}
}
        !byte 0
t_tail  !text $0d
!ifdef CIADISK {
        !text "THE NEW TYPE (8521, 6526A) FAILS SOME", $0d
        !text "OF LORENZ'S TESTS BY DESIGN: ON A NEW", $0d
        !text "CIA THOSE ARE SKIPPED.", $0d
}
!ifdef VICE {
!ifdef SDR {
        !text "REAL 6526S OF WORKING MACHINES DIFFER", $0d
        !text "HERE: SOME FAIL MANY OF THESE PROGRAMS.", $0d
        !text "A FAIL DOES NOT MEAN A BROKEN CHIP.", $0d
} else {
        !text "MADE FOR THE OLD TYPE: A NEW ONE (8521,", $0d
!ifdef VICE2 {                  ; SPONESHOT, ICRCONT and ICRONESHOT in stock
                                ; VICE with its new model; ICR2CONT and
                                ; ICR2ONESHT, which a real 8521 fails
                                ; (VICE's new model passes those two)
        !text "6526A) FAILS FIVE OF THEM BY DESIGN.", $0d
} else {                        ; in stock VICE with its new model
        !text "6526A) FAILS 16 OF THEM BY DESIGN.", $0d
}
}
}
!ifdef REU {                    ; all five pass with either model in VICE
        !text "THE CIA TYPE SHOULD NOT MATTER HERE.", $0d
        !text "EACH TEST IS ON THE DISK TWICE: AN", $0d
        !text "NTSC MACHINE RUNS THE -N ONES, WHOSE", $0d
        !text "TRANSFERS END BEFORE ITS FIRST BADLINE.", $0d, $0d
} else {
!ifdef SKIPS {
!ifdef VICE {
!ifdef VICE2 {
        !text "READLATCH AND HZSYNC0-6 ARE TIMED FOR", $0d
        !text "PAL: ON NTSC THEY ARE SKIPPED.", $0d
} else {
        !text "CIAINTIRQ IS TIMED FOR PAL: ON NTSC IT", $0d
        !text "IS SKIPPED.", $0d
}
} else {
        !text "TRIED ON PAL ONLY; NTSC SKIPS TODPAIR.", $0d, $0d
}
} else {
        !text "TRIED ON PAL MACHINES ONLY.", $0d, $0d
}
}
        !text $99, "GREEN", $05, ": PASSED, NEXT IN 3 SECONDS.", $0d
        !text $96, "RED", $05, ": FAILED, A KEY GOES ON.", $0d
!ifdef VICE {
        !text "NO END: RESTORE, OR RESET + SYS52224.", $0d
} else {
        !text "ONE RESULT SCREEN AT THE END.", $0d, $0d
}
        !text "STARTS IN 30 SECONDS, OR AT A KEY.", 0

; ---- the loader, as it runs at KBASE ----------------------------------------
kimg
!pseudopc KBASE {
k_base  jmp k_done
        jmp k_rec
        jmp k_next
        !text "FB"
k_seq   !byte 0
k_nrec  !byte 0
res_nm  !byte 0
res_st  !byte 0
!ifdef VICE {
res_pa  !word 1                 ; every program runs once: K_VRES writes
} else {                        ; the status only, this stays 1
res_pa  !word 0
}
res_er  !word 0
        !byte NEXPECT
k_lst   !word k_names           ; START sets it to the NTSC list there
        !word k_recs
        !word k_title
k_tmp   !byte 0
k_mach  !byte 0                 ; bit 0: CIA1 is a new type, bit 1: CIA2,
                                ; bit 2: an NTSC machine

; a test ended
k_done  sei
        cld
        ldx #$f6
        txs
!ifdef VICE {
        lda #<kv_rti            ; RESTORE does nothing from here on
        sta $0318
        lda #>kv_rti
        sta $0319
}
        lda #$2f
        sta $00
        lda #$37
        sta $01
        jsr k_rec
!ifdef VICE {
        jsr kv_boot             ; what the KERNAL does not put back
}
        jsr $fd15               ; KERNAL vectors
        jsr $fda3               ; CIAs as the KERNAL wants them
        lda $dc0d               ; nothing left pending (a held /NMI goes)
        lda $dd0d
        jsr $e5a0               ; VIC registers (the screen stays)
        lda #0                  ; black background: every text colour
        sta $d021               ; reads on it, on a composite display too
        clc
        ldx #23                 ; the row above the bottom one: many tests
        ldy #0                  ; keep their own status on the last row
        jsr PLOT
        lda res_st
        cmp #1
        beq k_fail
        ldx #13                 ; light green: passed
        cmp #0
        beq +
        ldx #7                  ; yellow: skipped
!ifdef VICE {
        cmp #3
        bne +
        ldx #10                 ; light red: hung, and on without a key
        stx $d020
        ldx #t_hung - k_text
        bne ++
}
+       stx $d020
        ldx #t_ok - k_text
++      jsr k_msg
        jsr k_nextn
        cli
        lda $a2                 ; 3 s on the jiffy clock
        clc
        adc #180
        sta k_tmp
-       lda $a2
        cmp k_tmp
        bne -
        beq k_adv
k_fail  lda #10                 ; light red: failed
        sta $d020
        ldx #t_bad - k_text
        jsr k_msg
        jsr k_nextn
        cli
        lda #0
        sta $c6
-       jsr GETIN
        beq -
k_adv   inc k_seq
        ; fall through

; load and run program number k_seq
k_next  sei
        cld
        ldx #$f6
        txs
        lda #$37
        sta $01
        jsr $ffcc               ; default input and output
        jsr $e3bf               ; BASIC's zero page: a test may have used it
        lda k_seq
        cmp #NFILE
        bcc +
        jmp k_stop
+
!ifdef SKIPS {
        tax                     ; a program that a fitted CIA's type fails
        lda k_skip,x            ; by design, or one made for the other
        and k_mach              ; video standard, is recorded as skipped
        beq +
        lda #2
        sta res_st
!ifndef VICE {                  ; (the VICE build's res_pa stays 1: no
        lda #0                  ; program there writes it)
        sta res_pa
        sta res_pa+1
        sta res_er
        sta res_er+1
}
        jsr k_rec
        inc k_seq
        jmp k_next
+       lda k_seq
}
        jsr k_nptr
        ldy #0
        lda ($fb),y             ; the name's length
        pha
        inc $fb
        bne +
        inc $fc
+       pla
        ldx $fb
        ldy $fc
        jsr SETNAM
        lda #1
        ldx $ba
        cpx #8
        bcs +
        ldx #8
+       ldy #0
        jsr SETLFS
        lda #TOKEN
        sta K_TOKEN
        lda #0
        sta $9d
        cli
!ifdef VICE {
        lda #4                  ; a program that drove CIA2's port can leave
        sta k_try               ; the drive deaf to the first call: four
k_load                          ; tries, a second apart
}
        lda #0
        ldx #$01
        ldy #$08
        jsr LOAD
!ifdef VICE {
        bcc ++
        dec k_try
        beq k_lderr
        lda $a2
        adc #59                 ; (carry set)
-       cmp $a2
        bne -
        beq k_load
++
} else {
        bcs k_lderr
}
        stx $2d
        sty $2e
        lda #0                  ; a black border and an empty screen with
        sta $d020               ; white colour RAM for the next program
        lda #$93
        jsr CHROUT
        ldx #0                  ; colour RAM white here: the second KERNAL
        lda #1                  ; revision's clear fills it with the
-       sta $d800,x             ; background colour, and what a test stores
        sta $d900,x             ; straight into screen memory would not
        sta $da00,x             ; show
        sta $db00,x
        inx
        bne -
!ifdef VICE {
!ifdef N_SPDISK {
        ; The two cia-sp-test programs time single cycles with the screen
        ; on: run by hand a badline now and then lands in the measurement.
        ; They run with the screen off (k_done turns it on again with
        ; their output still there).
        lda k_seq
        sec
        sbc #N_SP
        cmp #2
        bcs +
        lda #$0b
        sta $d011
+
}
        lda $0326               ; CHROUT through kv_out while the program
        sta kv_k+1              ; runs (k_done's vector reset ends it)
        lda $0327
        sta kv_k+2
        lda #<kv_out
        sta $0326
        lda #>kv_out
        sta $0327
        lda #3                  ; hung, until the program's end says else
        sta res_st
        lda #1
        sta res_er
        lda #<kv_nmi            ; the RESTORE key
        sta $0318
        lda #>kv_nmi
        sta $0319
        lda #<KBASE             ; the RAM vector, for a program that banks
        sta $fffa               ; the KERNAL out and sets none
        lda #>KBASE
        sta $fffb
}
        jsr $a659               ; CLR
        jsr $a533               ; relink
        jmp $a7ae               ; RUN
k_lderr lda #7                  ; yellow: could not load
        sta $d020
k_stop  lda #0
        sta K_TOKEN
        jmp ($a002)             ; BASIC warm start

; record RES_*; the name is the running program's unless res_nm is set
k_rec   ldx k_nrec
        cpx #NRECS
        bcs +
        txa
        asl
        sta k_tmp
        asl
        clc
        adc k_tmp
        tay                     ; record * RECLEN
        ldx res_nm
        bne ++
        ldx k_seq
        inx
++      dex
        txa
        sta k_recs,y
        lda res_st
        sta k_recs+1,y
        lda res_pa
        sta k_recs+2,y
        lda res_pa+1
        sta k_recs+3,y
        lda res_er
        sta k_recs+4,y
        lda res_er+1
        sta k_recs+5,y
        inc k_nrec
+       lda #0
        sta res_nm
        rts

; ($fb) = the name entry of program A
k_nptr  tax
        lda k_lst
        sta $fb
        lda k_lst + 1
        sta $fc
        cpx #0
        beq ++
-       clc
        lda $fb
        adc #NAMELEN
        sta $fb
        bcc +
        inc $fc
+       dex
        bne -
++      rts

; print the text at k_text + X
k_msg   lda k_text,x
        beq +
        jsr CHROUT
        inx
        bne k_msg
+       rts

; print the next program's name
k_nextn ldx k_seq
        inx
        cpx #NFILE
        bcs +
        txa
        jsr k_nptr
        ldy #0
        lda ($fb),y
        sta k_tmp
-       iny
        lda ($fb),y
        jsr CHROUT
        cpy k_tmp
        bne -
+       ldy $d3                 ; blank the rest of the row over the test's
        lda #$20                ; screen: ($d1) is the logical line, and the
-       sta ($d1),y             ; row is its second half (columns 40 to 79)
        iny                     ; when the test's printing linked it to the
        cpy #40                 ; row above; never past the row, whose next
        beq +                   ; holds the test's own status
        cpy #80
        bne -
+       lda #1                  ; white for what the next program prints
        sta $0286
        rts

!ifdef VICE {
; CHROUT while a VICE program runs: the KERNAL's, and after a clear
; (CHR$(147)) colour RAM in the cursor colour, as the KERNAL's third
; revision leaves it.  The second fills it with the background colour,
; and programs that clear the screen themselves and then store into
; screen memory (1ALARM, 5TOD, 6TOD) would show no numbers.  Registers
; and carry as CHROUT leaves them.
kv_out  jsr kv_k
        cmp #$93
        bne +
        pha
        txa
        pha
        ldx #0
        lda $0286
-       sta $d800,x
        sta $d900,x
        sta $da00,x
        sta $db00,x
        inx
        bne -
        pla
        tax
        pla
        clc
+       rts
kv_k    jmp $ffff               ; the KERNAL's CHROUT (k_next sets it)
k_try   !byte 0                 ; tries left to load the next program

; NMI while a VICE program runs that leaves $0318 alone.  No CIA2 source:
; the RESTORE key, the program is given up.
kv_nmi  pha
        lda $dd0d
        bmi +
        jmp k_done
+       pla
kv_rti  rti

; Both CIAs as a reset leaves them, where the KERNAL's own set-up
; (IOINIT, called next) does not reach: these programs are written to
; be run after power-on.  Timers stopped, latches and counters $FFFF,
; the TOD input bit and the alarm-write bit clear, the clock stopped at
; 1:00:00.0, the alarm at 0:00:00.0, no read latch, the flags read.
kv_boot ldx #$dd
-       stx $fc
        lda #0
        sta $fb
        ldy #$0e
        sta ($fb),y             ; CRA: stopped, TOD input bit clear
        iny
        sta ($fb),y             ; CRB: stopped, writes go to the clock
        ldy #$0b
        lda #1
        sta ($fb),y             ; hours: the clock stops
        lda #0
        dey
        sta ($fb),y
        dey
        sta ($fb),y
        dey
        sta ($fb),y             ; tenths: it starts
        ldy #$0b
        lda #1
        sta ($fb),y             ; and stops again, at 1:00:00.0
        ldy #$0f
        lda #$80
        sta ($fb),y             ; writes go to the alarm
        lda #0
        ldy #$0b
--      sta ($fb),y             ; alarm 0:00:00.0
        dey
        cpy #$07
        bne --
        ldy #$0f
        sta ($fb),y
        ldy #$08
        lda ($fb),y             ; a read latch is released
        lda #$ff
        ldy #$04
--      sta ($fb),y             ; latches $FFFF (low byte first: the high
        iny                     ; byte loads a stopped counter)
        cpy #$08
        bne --
        ldy #$0d
        lda ($fb),y             ; flags read
        dex
        cpx #$db
        bne -
        rts
}

k_text
t_ok    !text $99, "OK - NEXT ", 0
t_bad   !text $96, "FAILED - A KEY FOR ", 0
!ifdef VICE {
t_hung  !text $96, "HUNG - NEXT ", 0
}

; the chain's programs, in order, then names used only in the record
!ifdef VICE {
!ifdef SDR {
k_title !text "FIREBAY SDR TEST"   ; the list and the record: at VTAB
} else {
!ifdef VICE2 {
k_title !text "FIREBAY VICE TWO"   ; the list and the record: at VTAB
} else {
k_title !text "FIREBAY VICE ONE"   ; the list and the record: at VTAB
}
}
}
!ifndef VICE {
!ifdef REU {
k_title !text "FIREBAY REU TEST"
k_names                         ; PAL: transfers from raster line 251
        +name "REUBUS"
        +name "REUSWEEP"
        +name "REUTIME"
        +name "REUSTEP"
        +name "REUCR"
        +name "RESULT"
NFILE   = (* - k_names) / NAMELEN
NEXPECT = NFILE - 1             ; one record per program but RESULT
k_namen                         ; NTSC: from line 244, the first after the
        +name "REUBUS-N"        ; last badline (-DNTSC=1 builds)
        +name "REUSWEEP-N"
        +name "REUTIME-N"
        +name "REUSTEP-N"
        +name "REUCR-N"
        +name "RESULT"
!if * - k_namen != NFILE * NAMELEN { !error "k_namen: one name per program" }
} else {
k_title !text "FIREBAY CIA TEST"
k_names
        +name "CIA1PB6N"
        +name "CIA2PB6N"
        +name "CIA1PB7N"
        +name "CIA2PB7N"
        +name "CNTDEFN"
        +name "CNTO2N"
        +name "FLIPOSN"
        +name "ICR01N"
        +name "IMRN"
        +name "LOADTHN"
        +name "ONESHOTN"
        +name "CIA1TB123N"
        +name "CIA2TB123N"
        +name "CIA1TABN"
        +name "CIA1TA"
        +name "CIA1TB"
        +name "CIA2TA"
        +name "CIA2TB"
        +name "TESTER23"
        +name "NMILOCK"
        +name "DDRBANK"
        +name "TODPAIR"
        +name "RESULT"
NFILE   = (* - k_names) / NAMELEN
NEXPECT = NFILE - 1             ; one record per program but RESULT
; Which socket's new CIA type (8521) each program fails with by design
; (bit 0: CIA1, bit 1: CIA2), or that an NTSC machine does not run (bit
; 2), in the list's order.  The types measured in stock
; VICE with its new model in one socket at a time: the interrupt comes
; a cycle earlier there, and these programs time it.
k_skip  !byte 0, 0, 0, 0        ; CIA1PB6N CIA2PB6N CIA1PB7N CIA2PB7N
        !byte 0, 0, 0           ; CNTDEFN CNTO2N FLIPOSN
        !byte 3, 1              ; ICR01N IMRN
        !byte 0, 0, 0, 0        ; LOADTHN ONESHOTN CIA1TB123N CIA2TB123N
        !byte 1, 1, 1           ; CIA1TABN CIA1TA CIA1TB
        !byte 2, 2              ; CIA2TA CIA2TB
        !byte 0, 0, 0           ; TESTER23 NMILOCK DDRBANK
        !byte 4, 0              ; TODPAIR (bit 2: timed for PAL) RESULT
!if * - k_skip != NFILE { !error "k_skip: one byte per program" }
}
}
!ifndef VICE {
NRECS   = NEXPECT               ; only the loader records: one per program
k_recs  !fill NRECS * RECLEN, 0
}
!ifdef VICE {
; The end of a VICE test program: its store to the VICE testbench's
; result register ($D7FF: 0 = passed) is a jump to here instead
; (vice_chain.py), with the value in Y (+0), A (+1) or X (+2).
; Only the status is written (and the errors as the same 0 or 1): in
; this build nothing else writes res_pa (1) or the high bytes (0), and
; k_rec clears res_nm, so each record reads PASS or FAIL.
!if * > K_VRES { !error "the loader runs into K_VRES" }
        !fill K_VRES - *, 0
        tya                     ; +0: the verdict in Y
        tax                     ; +1: in A
        cpx #0                  ; +2: in X
        beq +
        ldx #1                  ; failed
+       stx res_st
        stx res_er
        jmp k_done
}
k_end
}
!if k_end - k_base > $400 { !error "the loader does not fit in 4 pages" }
!if K_SEQ != k_seq { !error "fbchain.inc: K_SEQ" }
!if K_NREC != k_nrec { !error "fbchain.inc: K_NREC" }
!if RES_NAME != res_nm { !error "fbchain.inc: RES_NAME" }
!if RES_ST != res_st { !error "fbchain.inc: RES_ST" }
!if RES_PASS != res_pa { !error "fbchain.inc: RES_PASS" }
!if RES_ERR != res_er { !error "fbchain.inc: RES_ERR" }
        !fill $400 - (k_end - k_base), 0

!ifdef VICE {
; The VICE CIA test programs (vice_chain.py) and their record, at
; VTAB (fbchain.inc): START copies this block there.
vimg
!pseudopc VTAB {
v_base
k_names
!ifdef SDR {
; shiftregister/cia-sdr-icr, CIA1 (C1SDR) and CIA2 (C2SDR): 0, 3, 19 and
; 39 one timer value each, the -7F ones every value from theirs up to
; $7F, T2 the test2 program (from 0).  Real 6526s of working machines
; differ in them, so they are a disk of their own, not the VICE set.
        +name "C1SDR0"
        +name "C1SDR3"
        +name "C1SDR19"
        +name "C1SDR39"
        +name "C1SDR0-7F"
        +name "C1SDR1-7F"
        +name "C1SDR4-7F"
        +name "C1SDRT2-7F"
        +name "C2SDR0"
        +name "C2SDR3"
        +name "C2SDR19"
        +name "C2SDR39"
        +name "C2SDR0-7F"
        +name "C2SDR1-7F"
        +name "C2SDR4-7F"
        +name "C2SDRT2-7F"
        +name "RESULT"
NFILE   = (* - k_names) / NAMELEN
NPROGS  = 16
} else {
!ifdef VICE2 {
; POWERUP and FROGGER need the TOD clocks as a reset leaves them: they
; come first, and the disk is started after a reset.
        ; the TOD clocks as a reset leaves them
        +name "POWERUP"
        +name "FROGGER"
        ; the clock
        +name "HAMMERFST0"
        +name "HAMMERFST1"
        +name "WRITESTOP"
        +name "READLATCH"
        +name "4TOD"
        +name "4TODCIA1"
        +name "5TOD"
        +name "6TOD"
        +name "VARIOUS15"
        ; the alarm
        +name "ALARM"
        +name "0ALARM"
        +name "1ALARM"
        +name "ALARMCOND"
        +name "ALARMCOND2"
        ; invalid digits
        +name "FIX-HOUR"
        +name "FIX-MIN"
        +name "FIX-SEC"
        +name "FIX-TSEC"
        ; the 50 / 60 Hz divider
        +name "HZSYNC0"
        +name "HZSYNC1"
        +name "HZSYNC2"
        +name "HZSYNC3"
        +name "HZSYNC4"
        +name "HZSYNC5"
        +name "HZSYNC6"
        ; the serial port
N_SP    = (* - k_names) / NAMELEN       ; the two cia-sp-test programs
        +name "SPCONT"
        +name "SPONESHOT"
        +name "ICRCONT"
        +name "ICRONESHOT"
        +name "ICR2CONT"
        +name "ICR2ONESHT"
        +name "SDRINIT"
        +name "SDRDELAY"
        +name "SDRLOAD"
        +name "RESULT"
NFILE   = (* - k_names) / NAMELEN
NPROGS  = 36
; Skipped (bit 2) on an NTSC machine: they time the clock, or the change
; of its input bit, in PAL frames.  One line per group of the list.
k_skip  !byte 0, 0
        !byte 0, 0, 0, 4, 0, 0, 0, 0, 0
        !byte 0, 0, 0, 0, 0
        !byte 0, 0, 0, 0
        !byte 4, 4, 4, 4, 4, 4, 4
        !byte 0, 0, 0, 0, 0, 0, 0, 0, 0
        !byte 0                 ; RESULT
!if * - k_skip != NFILE { !error "k_skip: one byte per program" }
} else {
        ; the timers
        +name "TBTEST"
        +name "TBTIMER"
        +name "TBTIMER1"
        +name "VARIOUS1"
        +name "VARIOUS2"
        +name "VARIOUS9"
        +name "RELOAD0A"
        +name "RELOAD0B"
        ; timer B counting timer A
        +name "VARIOUS6"
        +name "VARIOUS7"
        +name "VARIOUS8"
        +name "VARIOUS14"
N_BC    = (* - k_names) / NAMELEN       ; on NTSC BCOUNTSA-N (START)
        +name "BCOUNTSA"
        ; their interrupts
        +name "VARIOUS3"
        +name "VARIOUS3A"
        +name "VARIOUS4"
        +name "VARIOUS5"
        +name "CIATIMER"
        +name "CIAINTIRQ"
        +name "CIAINTNMI"
        +name "ACKNCIA1"
        +name "ACKNCIA2"
        +name "IRQNMI"
        +name "IRQDELAY"
        +name "IRQDELAY1S"
        +name "IRQDELAY2"
        +name "IRQDLYC2"
        +name "IRQDLYC2-1"
        ; PB6 and PB7
        +name "VARIOUS10"
        +name "VARIOUS11"
        +name "VARIOUS12"
        +name "VARIOUS13"
        +name "PB6PB7"
        ; register access
        +name "CIAMIRRORS"
        +name "DD0DRW"
        +name "RESULT"
NFILE   = (* - k_names) / NAMELEN
NPROGS  = 35
; Skipped (bit 2) on an NTSC machine: CIAINTIRQ fails there or not by
; where in the frame it starts, with a 6526 in stock VICE too.  One line
; per group of the list.
k_skip  !byte 0, 0, 0, 0, 0, 0, 0, 0
        !byte 0, 0, 0, 0, 0
        !byte 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
        !byte 0, 0, 0, 0, 0
        !byte 0, 0
        !byte 0                 ; RESULT
!if * - k_skip != NFILE { !error "k_skip: one byte per program" }
}
}
NEXPECT = NFILE - 1             ; one record per program but RESULT
NRECS   = NEXPECT
k_recs  !fill NRECS * RECLEN, 0
v_end
}
!if v_end - v_base > VTABLEN { !error "the list and the record: past VTABLEN" }
!if NRECS * RECLEN > 256 { !error "k_rec and RESULT index the record with 8 bits" }
!if NFILE != NPROGS + 1 { !error "the intro text gives another number of programs" }
        !fill VTABLEN - (v_end - v_base), 0
}
