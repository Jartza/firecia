# Source of the test disks' loader and changes

The VICE test programs on the disks are changed so that they run one
after another on a real C64.  These files are the source of those
changes and of the loader:

| File | What it is |
|---|---|
| [vice_chain.py](vice_chain.py) | changes a VICE test program so that it reports its result to the loader |
| [fbchain.asm](fbchain.asm) | `START`: the start screen and the loader, for all five disks |
| [fbchain.inc](fbchain.inc) | the loader's addresses, and macros for a test's end |
| [fbresult.asm](fbresult.asm) | `RESULT`: the result screen |

The VICE programs' own sources are in the VICE repository:
[testprogs/CIA](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/CIA/)
and
[testprogs/interrupts](https://sourceforge.net/p/vice-emu/code/HEAD/tree/testprogs/interrupts/).
They are free software under the GNU General Public License, version 2
or later.

## Licence

The files in this folder and the three VICE disks
(`firebay_vice_test.d64`, `firebay_vice2_test.d64`,
`firebay_sdr_test.d64`) are free software under the same licence, the
GNU General Public License, version 2 or later: [COPYING](COPYING).
They come without any warranty.

The CIA disk and the REU disk are not under this licence.

## Building

You need Python 3 and the [ACME](https://sourceforge.net/projects/acme-crossass/)
assembler.  Run the commands in this folder.

To change a VICE program (the last argument is a folder for temporary
files):

    python3 vice_chain.py <VICE's file>.prg <new file>.prg <folder>

`HZSYNC6` has one more change, made before that: the last byte of
`hzsync6.prg` is 15 instead of 6, which allows 14 wrong readings
instead of 5.

`START` and `RESULT`:

| Disk | `START` | `RESULT` |
|---|---|---|
| CIA | `acme -f cbm -o start.prg fbchain.asm` | `acme -f cbm -o result.prg fbresult.asm` |
| REU | `acme -DREU=1 -f cbm -o start.prg fbchain.asm` | as for the CIA disk |
| VICE one | `acme -DVICE=1 -f cbm -o start.prg fbchain.asm` | `acme -DHUNG=1 -f cbm -o result.prg fbresult.asm` |
| VICE two | `acme -DVICE=1 -DVICE2=1 -f cbm -o start.prg fbchain.asm` | as for VICE one |
| SDR | `acme -DVICE=1 -DSDR=1 -f cbm -o start.prg fbchain.asm` | as for VICE one |

The files go on the disk in the order of the tables below, `START`
first and `RESULT` after the last test.  The loader finds them by name.

## Which VICE program is which

### `firebay_vice_test.d64`

| On the disk | VICE's file |
|---|---|
| `TBTEST` | `test.prg` |
| `TBTIMER` | `timer.prg` |
| `TBTIMER1` | `timer_test1.prg` |
| `VARIOUS1` | `cia1.prg` |
| `VARIOUS2` | `cia2.prg` |
| `VARIOUS9` | `cia9.prg` |
| `RELOAD0A` | `reload0a.prg` |
| `RELOAD0B` | `reload0b.prg` |
| `VARIOUS6` | `cia6.prg` |
| `VARIOUS7` | `cia7.prg` |
| `VARIOUS8` | `cia8.prg` |
| `VARIOUS14` | `cia14.prg` |
| `BCOUNTSA` | `cmp-b-counts-a-old.prg` |
| `VARIOUS3` | `cia3.prg` |
| `VARIOUS3A` | `cia3a.prg` |
| `VARIOUS4` | `cia4.prg` |
| `VARIOUS5` | `cia5.prg` |
| `CIATIMER` | `cia-timer-oldcias.prg` |
| `CIAINTIRQ` | `cia-int-irq.prg` |
| `CIAINTNMI` | `cia-int-nmi.prg` |
| `ACKNCIA1` | `cia1.prg` |
| `ACKNCIA2` | `cia2.prg` |
| `IRQNMI` | `irqnmi-old.prg` |
| `IRQDELAY` | `irqdelay.prg` |
| `IRQDELAY1S` | `irqdelay-oneshot.prg` |
| `IRQDELAY2` | `irqdelay2.prg` |
| `IRQDLYC2` | `irqdelay-cia2.prg` |
| `IRQDLYC2-1` | `irqdelay-cia2-oneshot.prg` |
| `VARIOUS10` | `cia10.prg` |
| `VARIOUS11` | `cia11.prg` |
| `VARIOUS12` | `cia12.prg` |
| `VARIOUS13` | `cia13.prg` |
| `PB6PB7` | `main.prg` |
| `CIAMIRRORS` | `ciamirrors.prg` |
| `DD0DRW` | `dd0drw.prg` |

On NTSC machines `BCOUNTSA-N` runs in place of `BCOUNTSA`.  It comes
after `RESULT` on the disk and is VICE's
`cmp-b-counts-a-old_ntsc.prg`.

### `firebay_vice2_test.d64`

| On the disk | VICE's file |
|---|---|
| `POWERUP` | `powerup.prg` |
| `FROGGER` | `frogger.prg` |
| `HAMMERFST0` | `hammerfist0.prg` |
| `HAMMERFST1` | `hammerfist1.prg` |
| `WRITESTOP` | `write-stop.prg` |
| `READLATCH` | `read-latch.prg` |
| `4TOD` | `4tod.prg` |
| `4TODCIA1` | `4todcia1.prg` |
| `5TOD` | `5tod.prg` |
| `6TOD` | `6tod.prg` |
| `VARIOUS15` | `cia15.prg` |
| `ALARM` | `alarm.prg` |
| `0ALARM` | `0alarm.prg` |
| `1ALARM` | `1alarm.prg` |
| `ALARMCOND` | `alarm-cond.prg` |
| `ALARMCOND2` | `alarm-cond2.prg` |
| `FIX-HOUR` | `fix-hour.prg` |
| `FIX-MIN` | `fix-min.prg` |
| `FIX-SEC` | `fix-sec.prg` |
| `FIX-TSEC` | `fix-tsec.prg` |
| `HZSYNC0` | `hzsync0.prg` |
| `HZSYNC1` | `hzsync1.prg` |
| `HZSYNC2` | `hzsync2.prg` |
| `HZSYNC3` | `hzsync3.prg` |
| `HZSYNC4` | `hzsync4.prg` |
| `HZSYNC5` | `hzsync5.prg` |
| `HZSYNC6` | `hzsync6.prg` |
| `SPCONT` | `cia-sp-test-continues-old.prg` |
| `SPONESHOT` | `cia-sp-test-oneshot-old.prg` |
| `ICRCONT` | `cia-icr-test-continues-old.prg` |
| `ICRONESHOT` | `cia-icr-test-oneshot-old.prg` |
| `ICR2CONT` | `cia-icr-test2-continues.prg` |
| `ICR2ONESHT` | `cia-icr-test2-oneshot.prg` |
| `SDRINIT` | `cia-sdr-init.prg` |
| `SDRDELAY` | `cia-sdr-delay.prg` |
| `SDRLOAD` | `cia-sdr-load.prg` |

### `firebay_sdr_test.d64`

| On the disk | VICE's file |
|---|---|
| `C1SDR0` | `cia1-sdr-icr-0.prg` |
| `C1SDR3` | `cia1-sdr-icr-3.prg` |
| `C1SDR19` | `cia1-sdr-icr-19.prg` |
| `C1SDR39` | `cia1-sdr-icr-39.prg` |
| `C1SDR0-7F` | `cia1-sdr-icr-0_7f.prg` |
| `C1SDR1-7F` | `cia1-sdr-icr-1_7f.prg` |
| `C1SDR4-7F` | `cia1-sdr-icr-4_7f.prg` |
| `C1SDRT2-7F` | `cia1-sdr-icr-test2-0_7f.prg` |
| `C2SDR0` | `cia2-sdr-icr-0.prg` |
| `C2SDR3` | `cia2-sdr-icr-3.prg` |
| `C2SDR19` | `cia2-sdr-icr-19.prg` |
| `C2SDR39` | `cia2-sdr-icr-39.prg` |
| `C2SDR0-7F` | `cia2-sdr-icr-0_7f.prg` |
| `C2SDR1-7F` | `cia2-sdr-icr-1_7f.prg` |
| `C2SDR4-7F` | `cia2-sdr-icr-4_7f.prg` |
| `C2SDRT2-7F` | `cia2-sdr-icr-test2-0_7f.prg` |
