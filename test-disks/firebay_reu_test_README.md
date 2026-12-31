# Firebay REU test (`firebay_reu_test.d64`)

Five tests that use a RAM expansion unit to read and write the CIAs'
registers on every single cycle, which the CPU cannot do.  Takes about
3 minutes.  **Needs a 1700, 1764 or 1750 REU, or a compatible one**;
without it every test is skipped.  Remove anything from the user port
and the control ports first.

## Running it

`LOAD"*",8,1` and `RUN`.  The tests start after 30 seconds, or at a key.

- **Green border:** passed, the next test starts in 3 seconds.
- **Red border:** failed; a key goes on.
- **Result screen at the end:** every test with its passes and errors.
  Green = everything passed, red = something failed, yellow = something
  was skipped.

After a crash, reset and `LOAD"RESULT",8` + `RUN` shows how far it got.

## What it tests

| Program | Tests |
|---|---|
| `REUBUS` | timers, interrupt register and port B read or written every cycle, each byte checked |
| `REUSWEEP` | bursts of 1 to 4096 writes in a row to port B |
| `REUTIME` | whether the timers keep counting correctly during such bursts |
| `REUSTEP` | the same for each of the 16 registers of both CIAs |
| `REUCR` | a timer control register written every cycle while the timer underflows every cycle |

The names ending in `-N` are the same tests timed for NTSC; the disk
picks the right ones by itself.  The CIA type (old or new) should not
matter here.

All five were written during the development of FireCIA.

## Good to know

A failure here can also come from the REU's own bus timing.  On a
cartridge with REU timing settings, check those before blaming the CIA.
