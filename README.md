# FireCIA

FireCIA is a newly built replacement for the MOS 6526 and MOS 8520 CIA
chips. It goes into the machine's CIA socket, with no other change to the
machine, and a switch on the board selects which of the two it acts as.

**6526**: the chip behind the Commodore 64's and 128's keyboard,
joysticks, timers, serial bus and user port.  FireCIA acts like the original
6526 type: software that tells CIA types apart sees an "old type", not
the later 8521 (some chips marked 6526A are really 8521s).

**8520**: the CIA of the Amiga and of Commodore's 1581 disk drive.  In
this mode FireCIA also works in the 1570 and 1571 disk drives,
replacing the 6526A in them.

FireCIA does everything the original chip does. Both timers, the interrupts, both I/O ports, the time-of-day clock and the serial port are all there, and they match the original's timing cycle for cycle on the real bus.

- Firmware and changelog: see -> [firmware](firmware/README.md)
- Test disks: see -> [test-disks](#test-disks)
- Something does not work: see -> [Reporting a problem](#reporting-a-problem)

## Where it runs

- Commodore 64, in either CIA socket, on several board revisions with
  original and replacement PLAs. **Use 6526 mode.**
- Commodore 128, in C64 mode and in C128 mode, including disk drive
  burst loading. **Use 6526 mode.**
- Amiga 500, 1000, 2000, 3000 and CDTV. Commodore disk drives 1570,
  1571 and 1581 (in the 1570 and 1571 it replaces the 6526A). **Use 8520 mode.**

## FireCIA is tested with

- The Lorenz CIA test suite and the VICE emulator's CIA test programs,
  on real machines.
- REU transfers to and from the CIA's registers.
- Many demos with their fast loaders, from real floppies (1541 /
  1541-II), an Ultimate II+ or a Pi1541, including: 13:37, 2600,
  Algorithmic Crusade, Aloft, Andropolis, Artillery, BluREU, Breadbin
  of Horror, Colors, Coma Light 13, Comaland, Commodore Christmas Demo
  2026, Deus Ex Machina, Edge of Disgrace, Flut, Lunatico, Mathematica,
  Memento Mori, Next Level, Next Round, No Bounds, One Megahertz,
  Quondam Tunneling, Star Wars demo, Storebror, The Lab, The Violators,
  Uncensored, Unsound Minds, We Are Demo, We Are New, We are the
  Anomaly, Wonderland XIII, Wonderland XIV.
- The Amiga: boot, keyboard and floppy; the demos Arte, Made in
  Croatia and The End; the CIA tests of DiagROM, Amiga Test Kit and
  VATest.

## Fitting

1. Set the slide switch on the bottom of the board first, as you cannot
   reach it once FireCIA is in its socket: 6526 for the C64 and C128,
   8520 for the Amiga and the disk drives.
2. Switch the machine off and unplug it.
3. Take the old CIA out of its socket.  A machine with a soldered-in
   CIA needs to have a socket soldered into it first.
4. Put FireCIA in the same way round, with the notch in the same
   direction as the original.

## Updating

The button and the USB connector are underneath the board, so it has to
come out of its socket first.

1. Switch the machine off and take FireCIA out of its socket.
2. Keep the button pressed while you connect FireCIA to a computer with
   a micro-USB cable.  It shows up as a USB drive named `FIRECIA`.
   Once you see the drive, you can release the button.
3. Copy the update file from [firmware](firmware/README.md) onto it.
   The drive goes away by itself when the update is done.
4. Wait 10 seconds.
5. Unplug the cable and put FireCIA back in its socket.

If the drive comes back within those 10 seconds, the file was not
accepted.  Download it again and repeat.

## Test disks

Test disks for checking the CIA in a real C64. They work with FireCIA, an original chip or any other replacement. Each disk runs all its tests automatically and shows the results at the end.

| Disk | Tests |
|---|---|
| [firebay_cia_test.d64](test-disks/firebay_cia_test.d64) ([README](test-disks/firebay_cia_test_README.md)) | Lorenz & Firebay: 22 tests of both CIAs, about half an hour |
| [firebay_vice_test.d64](test-disks/firebay_vice_test.d64) ([README](test-disks/firebay_vice_test_README.md)) | VICE's test programs: timers, interrupts, port B |
| [firebay_vice2_test.d64](test-disks/firebay_vice2_test.d64) ([README](test-disks/firebay_vice2_test_README.md)) | VICE's test programs: time-of-day clock, serial port |
| [firebay_sdr_test.d64](test-disks/firebay_sdr_test.d64) ([README](test-disks/firebay_sdr_test_README.md)) | the serial port very closely; to compare chips, not to judge them |
| [firebay_reu_test.d64](test-disks/firebay_reu_test.d64) ([README](test-disks/firebay_reu_test_README.md)) | the CIAs accessed on every cycle; needs an REU |

Most of the programs were written by others: see -> [credits](THIRD_PARTY.md)

## Ultimate II+ REU settings

The Ultimate II+'s bus timing settings matter a lot for REU transfers.
These worked in our tests, with "PHI2 edge recovery" disabled:

| Machine | CPU Addr valid after PHI2 | CPU Addr valid after PHI1 |
|---|---|---|
| C64 PAL (the defaults) | 96 ns | 144 ns |
| C64 NTSC | 64 ns | 112 ns |
| C128 PAL | 192 ns | 192 ns |

C128D models may need edge recovery: see the Ultimate II+
documentation.

## Reporting a problem

Open an [issue](https://github.com/Jartza/firecia/issues).  Tell which
machine you have, which socket FireCIA is in, the firmware version and
what happened.

Credits and third-party licences: see -> [THIRD_PARTY.md](THIRD_PARTY.md)

(C) Copyright 2026 Jari Tulilahti / Firebay refurb
