# Firebay SDR test (`firebay_sdr_test.d64`)

16 programs from the VICE emulator's test suite that look at one thing
very closely: **the interrupt register, read on every cycle while the
serial port sends a byte**.

**A failure here does not mean a broken chip.**  Real 6526s from working
machines give different results in these programs, which is why they are
not on the other VICE disks.  Use this disk to compare chips, not to
judge them.

## Running it

**Start it after a reset or power-on.**  `LOAD"*",8,1` and `RUN`.  The
tests start after 30 seconds, or at a key.

- **Green border:** passed, the next test starts in 3 seconds.
- **Red border:** failed; a key goes on.
- **A test that never ends:** press RESTORE.  If that does nothing,
  reset (do not power off) and type `SYS52224`.  It is recorded as
  failed and the run goes on.
- **Result screen at the end:** every test as PASS or FAIL.

## What it tests

The same eight programs for each chip: `C1...` for CIA1, `C2...` for
CIA2.  The number is the timer value that sets the serial port's speed.

| Program | Tests |
|---|---|
| `C1SDR0`, `C1SDR3`, `C1SDR19`, `C1SDR39` | one speed each |
| `C1SDR0-7F`, `C1SDR1-7F`, `C1SDR4-7F` | every speed from the first number up to `$7F`, stopping at the first failure |
| `C1SDRT2-7F` | a second version of the test, every speed from 0 to `$7F` |

The programs that go through every speed take about two minutes each
when they pass.

The programs are the VICE team's work; sources and background:
[testprogs/CIA/shiftregister/cia-sdr-icr](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/CIA/shiftregister/cia-sdr-icr/)
and [VICE bug 1219](https://sourceforge.net/p/vice-emu/bugs/1219/).
The loader that chains them was written during the development of FireCIA.

This disk is free software under the GNU General Public License,
version 2 or later.  Licence text, and the source of the loader and of
the changes: [test-disks/source](https://github.com/Jartza/firecia/tree/main/test-disks/source).
