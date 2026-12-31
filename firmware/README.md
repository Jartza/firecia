# FireCIA firmware

Current version: **beta-4**, `firecia-beta4-release.uf2`

One file holds both chips, 6526 and 8520.  How to update is in the
[main README](../README.md#updating).

# Version history

## beta-4 (2026-12-29)

- Time-of-day clock (6526): short glitches on the mains signal
  are now ignored (slow rise and fall).
- Timers (6526): now match an original chip in one more rare
  situation, including a well-known quirk of the old 6526: a program
  that reads the interrupt register at exactly the wrong moment misses
  timer B's flag.
- Timers (both chips): when timer B counts timer A, it no longer
  counts one step too many in a rare case right after it is started.
- Seven more of the VICE emulator's CIA test programs pass.

## beta-3 (2026-12-26)

- Time-of-day clock (6526): now matches an original chip when
  it is set to a time that does not exist, such as 75 minutes, and when
  it is switched between 60 Hz and 50 Hz while it runs.
- Five more of the VICE emulator's CIA test programs pass.
- The 8520 is the same as in beta-2.

## beta-2 (2026-12-21)

- Serial port (6526): now matches an original chip in a few
  rare situations that some test programs check for.  The VICE
  `cia-sdr-icr` tests now pass.
- Time-of-day clock adjusted to work alongside the serial port fix.
- A small electrical change on one input pin, to match an original CIA
  (both chips).

## beta-1 (2026-12-15)

- The first beta release.
