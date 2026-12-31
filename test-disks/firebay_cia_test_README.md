# Firebay CIA test (`firebay_cia_test.d64`)

The main test disk: 22 tests of both 6526 CIAs in a C64, run one after
another.  Takes about half an hour.  Remove anything from the user port
and the control ports first.

## Running it

`LOAD"*",8,1` and `RUN`.  The start screen shows which CIA type (old
6526 or new 8521) it found in each socket, and whether the machine is
PAL or NTSC.  The tests start after 30 seconds, or at a key.

- **Green border:** passed, the next test starts in 3 seconds.
- **Red border:** failed; a key goes on.
- **Result screen at the end:** every test with its passes and errors.
  Green = everything passed, red = something failed, yellow = something
  was skipped.

After a crash, reset and `LOAD"RESULT",8` + `RUN` shows how far it got.

## What it tests

| Program | Tests |
|---|---|
| `CIA1PB6N`, `CIA2PB6N`, `CIA1PB7N`, `CIA2PB7N` | timer output on port B, bits 6 and 7 |
| `CNTDEFN`, `CNTO2N` | the CNT pin's default level; a timer switched between CNT and the clock |
| `FLIPOSN`, `ONESHOTN`, `LOADTHN` | one-shot mode, and loading the timer's high byte |
| `ICR01N`, `IMRN` | interrupt flags and mask, to the cycle |
| `CIA1TB123N`, `CIA2TB123N` | timer B in the three cycles after a start, stop or load |
| `CIA1TABN` | timer B counting timer A, with port B and the interrupt flags, cycle by cycle |
| `CIA1TA`, `CIA1TB`, `CIA2TA`, `CIA2TB` | each timer in every combination of start values and modes |
| `TESTER23` | switches the VIC bank through CIA2 in twelve ways and checks that no RAM changed |
| `NMILOCK` | an NMI held low by a timer that underflows every cycle |
| `DDRBANK` | the VIC bank switched ten times a raster line under that NMI |
| `TODPAIR` | both time-of-day clocks against the mains (PAL, 50 Hz) |

The first 18 are from Wolfgang Lorenz's test suite; those with an `N`
at the end are changed to run 1000 times.  The original suite is in the
[VICE sources](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/general/Lorenz-2.15/).
The other four were written during the development of FireCIA.

## Good to know

- The new CIA type fails some of the Lorenz tests by design.  They are
  skipped when a new type is found: five for CIA1, three for CIA2
  (`ICR01N` is in both).
- `TODPAIR` is skipped on NTSC.
- The disk also has tools that are not part of the run, to load by
  name: `FCIATEST` (`TESTER23` and more, with a menu),
  `SRLOOP` (serial port between the two CIAs, needs a user port
  loopback plug), and `REURAM`, `REUBUS500`, `REUBUS500-N` (need an REU).
