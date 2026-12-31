# Firebay VICE test, disk one (`firebay_vice_test.d64`)

35 CIA test programs from the VICE emulator's test suite, run one after
another on a real C64: **timers, interrupts, port B and register
access**.  The clock and the serial port are on disk two
(`firebay_vice2_test.d64`).

## Running it

**Start it after a reset or power-on.**  `LOAD"*",8,1` and `RUN`.  The
tests start after 30 seconds, or at a key.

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
| `TBTEST`, `TBTIMER`, `TBTIMER1`, `VARIOUS1`, `VARIOUS2`, `VARIOUS9` | timers A and B: start, stop, load, counting the clock or CNT |
| `RELOAD0A`, `RELOAD0B` | changing a timer that runs with the value 0 |
| `VARIOUS6`, `VARIOUS7`, `VARIOUS8`, `VARIOUS14`, `BCOUNTSA` | timer B counting timer A |
| `VARIOUS3`, `VARIOUS3A`, `VARIOUS4`, `VARIOUS5` | the timers' interrupt flags |
| `CIATIMER`, `ACKNCIA1`, `ACKNCIA2` | reading the interrupt register right around a timer's underflow |
| `CIAINTIRQ`, `CIAINTNMI`, `IRQNMI` | the exact cycle of a timer's IRQ and NMI, and both at once |
| `IRQDELAY`, `IRQDELAY1S`, `IRQDELAY2`, `IRQDLYC2`, `IRQDLYC2-1` | the delay from a timer's underflow to its interrupt |
| `VARIOUS10` to `VARIOUS13`, `PB6PB7` | timers and port B, bits 6 and 7 |
| `CIAMIRRORS`, `DD0DRW` | the registers repeat every 16 bytes; an indexed store to `$DD0D` also reads it |

The `VARIOUS` programs are the suite's `ciavarious` tests under their
original numbers.  `VARIOUS15` is on disk two, as it tests the clock.

The programs are the VICE team's work; sources:
[testprogs/CIA](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/CIA/)
and [testprogs/interrupts](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/interrupts/).
The loader that chains them was written during the development of FireCIA.

This disk is free software under the GNU General Public License,
version 2 or later.  Licence text, and the source of the loader and of
the changes: [test-disks/source](https://github.com/Jartza/firecia/tree/main/test-disks/source).

## Good to know

- The tests are for the old CIA type (6526).  The new type (8521)
  fails 16 of them by design.
- `CIAINTIRQ` is skipped on NTSC.
