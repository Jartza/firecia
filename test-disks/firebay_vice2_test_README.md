# Firebay VICE test, disk two (`firebay_vice2_test.d64`)

36 CIA test programs from the VICE emulator's test suite, run one after
another on a real C64: **the time-of-day (TOD) clock and the serial
port**.  Timers, interrupts and port B are on disk one
(`firebay_vice_test.d64`).

## Running it

**Start it after a reset or power-on:** the first two tests need the
clocks as a reset leaves them.  `LOAD"*",8,1` and `RUN`.  The tests
start after 30 seconds, or at a key.

- **Green border:** passed, the next test starts in 3 seconds.
- **Red border:** failed; a key goes on.
- **A test that never ends:** press RESTORE.  If that does nothing,
  reset (do not power off) and type `SYS52224`.  It is recorded as
  failed and the run goes on.
- **Result screen at the end:** every test as PASS, FAIL or SKIP.
  Green = everything passed, red = something failed, yellow = something
  was skipped.

## What it tests

| Program | Tests |
|---|---|
| `POWERUP`, `FROGGER` | the clock as a reset leaves it |
| `VARIOUS15` | the clock in general |
| `WRITESTOP`, `READLATCH` | which writes stop and start it; the time held still while it is read |
| `ALARM`, `0ALARM`, `1ALARM`, `ALARMCOND`, `ALARMCOND2`, `HAMMERFST0`, `HAMMERFST1` | when the alarm fires |
| `4TOD`, `4TODCIA1`, `5TOD`, `6TOD` | the alarm when the clock is started again and again at 0:00:00.0 |
| `FIX-HOUR`, `FIX-MIN`, `FIX-SEC`, `FIX-TSEC` | how the clock counts on from invalid digits |
| `HZSYNC0` to `HZSYNC6` | the divider from the 50 / 60 Hz mains to tenths of a second |
| `SPCONT`, `SPONESHOT` | the number of serial port interrupts (from a game's copy protection) |
| `ICRCONT`, `ICRONESHOT`, `ICR2CONT`, `ICR2ONESHT` | the interrupt register while the serial port sends |
| `SDRINIT`, `SDRDELAY`, `SDRLOAD` | writing the serial data register, and the time to its interrupt |

The programs are the VICE team's work; sources:
[testprogs/CIA](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/CIA/).
The loader that chains them was written during the development of FireCIA.

This disk is free software under the GNU General Public License,
version 2 or later.  Licence text, and the source of the loader and of
the changes: [test-disks/source](https://github.com/Jartza/firecia/tree/main/test-disks/source).

## Good to know

- The tests are for the old CIA type (6526).  The new type (8521)
  fails five of them by design: `SPONESHOT`, `ICRCONT`, `ICRONESHOT`,
  `ICR2CONT` and `ICR2ONESHT`.
- `HZSYNC6` expects 6s and some 7s, but a good chip shows a few 1s too,
  as the mains drifts against the picture.  VICE's original allows 5
  wrong readings of 256; the copy on this disk allows 14, the most a
  good chip should show with the mains at 49.90 to 50.10 Hz.
- `READLATCH` and `HZSYNC0` to `HZSYNC6` are timed for PAL and are
  skipped on NTSC.
