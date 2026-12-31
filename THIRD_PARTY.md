# Credits and third-party code

## Thanks

What is known about the inside of the 6526 rests on the work of
**Wolfgang Lorenz**, who took its timers apart cycle by cycle and wrote
the test suite that proves it.  Thank you, and thank you to the VICE
team for their emulator and its test programs.

## In the firmware

The start-up and support code includes parts of:

- [Raspberry Pi Pico SDK](https://github.com/raspberrypi/pico-sdk),
  Copyright (c) 2020 Raspberry Pi (Trading) Ltd., BSD 3-clause licence.
  It includes parts of a printf by Marco Paland, MIT licence.
- [newlib](https://sourceware.org/newlib/), the C library: a few memory
  and string routines, Copyright (c) Arm Ltd, BSD 3-clause licence.

The full texts are in [firmware/LICENSES.txt](firmware/LICENSES.txt).

## On the test disks

Many programs on the disks in [test-disks](test-disks/) were written by
others.  Each disk's README says which ones.  Thank you to their
authors.

### Wolfgang Lorenz's C64 Emulator Test Suite 2.15

- On `firebay_cia_test.d64`: the first 18 tests.
- Terms: "Public Domain, no Copyright", in the suite's own words.
- Changes: 14 of them (the names ending in `N`) run 1000 times instead
  of once, and all report their result to the loader that runs the
  tests one after another.
- Original:
  [testprogs/general/Lorenz-2.15](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/general/Lorenz-2.15/)
  in the VICE sources.

### VICE test programs

- On `firebay_vice_test.d64`, `firebay_vice2_test.d64` and
  `firebay_sdr_test.d64`: all the tests.
- By the VICE team.  [VICE](https://vice-emu.sourceforge.io/) is free
  software under the GNU General Public License, version 2 or later
  ([full text](test-disks/source/COPYING)).  The three disks
  are under the same licence.
- Changes: each program reports its result to the loader instead of to
  the emulator, and `HZSYNC6` allows 14 wrong readings instead of 5.
  The source of the changes is in
  [test-disks/source](test-disks/source/README.md).
- Original sources:
  [testprogs/CIA](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/CIA/)
  and
  [testprogs/interrupts](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/interrupts/).
