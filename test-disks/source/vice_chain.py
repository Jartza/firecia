# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 Jari Tulilahti / Firebay refurb

"""Give a VICE CIA test program a chained end.

The VICE test programs report to the VICE testbench by a store to
$D7FF (0 = passed, $FF = failed; on a C64 that is a SID mirror).  Here
every such store (STA / STY / STX $D7FF) becomes a jump to the chain
loader's K_VRES (fbchain.inc), which records the verdict and loads the
next program.

Loaded by hand, with no chain run on, the program must behave as
before.  So it starts in a short entry routine appended after it: no
chain run -> it puts every original byte back and starts the program;
chain run -> it starts the program as patched.  The entry routine runs
before anything of the program does, so it does not matter that some
programs use the memory after their end.

How the entry routine gets control:
  - the BASIC line's SYS number, where the routine's address has four
    digits and nothing follows the number;
  - else a JMP over the program's first instruction, put back by the
    entry routine in both cases.

What else is patched, where the program has it:
  - packed programs (exomizer's "sfx basic": ciavarious): their verdict
    store exists only once unpacked, so the unpacker's last jump (to
    BASIC's RUN) goes through a hook in page 2 that patches it there;
  - the RESTORE key, which ends a test that hangs (fbchain.asm): a
    program with its own NMI vector does not reach the loader's handler.
    The TOD alarm programs read $DD0D in theirs and test the alarm bit:
    a $DD0D that reads 0 (no CIA2 source: the key) goes to the loader.
    4TODCIA1, whose NMI vector is its own start, gets the loader's.
    Programs that time the NMI are left alone;
  - cia-int fills RAM up to $FFFF, the loader's pages with it, and
    nearly all of zero page: its fill leaves out $C000-$CFFF, and zero
    page is kept in page $CB and put back before the loader runs.

usage: python3 -I vice_chain.py <in.prg> <out.prg> <work dir>
"""
import os
import re
import subprocess
import sys

SIL = os.path.dirname(os.path.abspath(__file__))     # fbchain.inc is here
ENTRY = {0x8C: 0, 0x8D: 1, 0x8E: 2}     # STY, STA, STX abs -> K_VRES entry

SFX_END = bytes.fromhex("2059a62033a54caea7")   # JSR CLR, JSR relink, JMP RUN
PACKED_STX = 0x0867     # ciavarious, unpacked: STX $D7FF (common.a65)
HOOK = 0x02C0           # page 2, free: the hook of a packed program
ZPSAVE = 0xCB00         # cia-int's zero page


def symbols():
    """The constants of fbchain.inc."""
    sym = {}
    for line in open(os.path.join(SIL, "fbchain.inc")):
        m = re.match(r"(\w+)\s*=\s*([^;]+)", line)
        if m:
            sym[m.group(1)] = eval(m.group(2).strip().replace("$", "0x"), {}, sym)
    return sym


def find_one(body, pat, what):
    """Offset of the only match of the regular expression pat, or None."""
    m = [x.start() for x in re.finditer(pat, bytes(body), re.S)]
    assert len(m) <= 1, "%s: %d places" % (what, len(m))
    return m[0] if m else None


def main():
    src, dst, work = sys.argv[1:4]
    sym = symbols()
    img = open(src, "rb").read()
    load = img[0] | (img[1] << 8)
    body = bytearray(img[2:])
    orig_body = bytes(body)
    end = load + len(body)
    name = os.path.basename(src)[:-4]

    # the BASIC line: link, line number, SYS, digits
    assert load == 0x0801 and body[4] == 0x9E, "%s: no SYS line" % src
    digits = re.match(rb"\d+", bytes(body[5:11])).group()
    orig = int(digits)
    plain_sys = len(digits) == 4 and body[9] == 0 and 1000 <= end <= 9999

    patches = []        # (address, assembler line): the chain's bytes
    routines = []       # code the patched places jump to
    armed = []          # run by the entry routine when a chain run is on

    sfx = body.find(SFX_END)
    if sfx >= 0:
        assert body.count(SFX_END) == 1
        a = load + sfx + 6
        patches.append((a, "jmp %d" % HOOK))
        armed += ["        ldx #hook_e - hook - 1",
                  "-       lda hook,x", "        sta %d,x" % HOOK,
                  "        dex", "        bpl -"]
        routines += ["hook    lda #$4c", "        sta %d" % PACKED_STX,
                     "        lda #<(K_VRES + 2)", "        sta %d" % (PACKED_STX + 1),
                     "        lda #>(K_VRES + 2)", "        sta %d" % (PACKED_STX + 2),
                     "        jmp $a7ae", "hook_e"]
        sites = []
    else:
        sites = [i for i in range(len(body) - 2)
                 if body[i] in ENTRY and body[i + 1] == 0xFF and body[i + 2] == 0xD7]
        if not sites:
            sys.exit("%s: no store to $D7FF" % src)

    # cia-int: STX $00A9 / STX $0118 with the page patched in, INX, BNE
    fill1 = find_one(body, rb"\x8e\xa9\x00\xe8\xd0.", "fill 1")
    fill2 = find_one(body, rb"\x8e\x18\x01\xe8\xd0.", "fill 2")
    zp = fill1 is not None and fill2 is not None
    if zp:
        for n, at, first in ((1, fill1 + 3, 0xC0), (2, fill2 + 3, 0xBF)):
            a = load + at
            back = a + 3 + body[at + 2] - 256
            patches.append((a, "jmp fill%d" % n))
            routines += ["fill%d   inx" % n, "        beq +", "        cpx #%d" % first,
                         "        bne ++", "        ldx #%d" % (first + 16),
                         "++      jmp %d" % back, "+       jmp %d" % (a + 3)]
        armed += ["        ldx #2", "-       lda $00,x", "        sta %d,x" % ZPSAVE,
                  "        inx", "        bne -"]
        routines += ["zback   ldy #2", "-       lda %d,y" % ZPSAVE, "        sta $0000,y",
                     "        iny", "        bne -", "        jmp K_VRES + 2"]
        assert [body[i] for i in sites] == [0x8E], "cia-int: the verdict is in X"

    for i in sites:
        patches.append((load + i, "jmp zback" if zp
                        else "jmp K_VRES + %d" % ENTRY[body[i]]))

    # an NMI handler PHA, LDA $DD0D, AND #$04, BEQ: RESTORE to the loader
    key = find_one(body, rb"\x48\xad\x0d\xdd\x29\x04\xf0.", "NMI handler")
    if key is not None:
        a = load + key + 4
        off = body[key + 7]
        no_alarm = a + 4 + off - (256 if off > 127 else 0)
        patches.append((a, "jmp nmi_k"))
        routines += ["nmi_k   bne +", "        jmp K_DONE",
                     "+       and #$04", "        bne +", "        jmp %d" % no_alarm,
                     "+       jmp %d" % (a + 4)]
    # 4TODCIA1: LDX #< LDY #> STX $FFFA STY $FFFB, to its own start
    vec = find_one(body, rb"\xa2.\xa0.\x8e\xfa\xff\x8c\xfb\xff", "NMI vector")
    if vec is not None and name == "4todcia1":
        patches.append((load + vec, "ldx #<K_DONE"))
        patches.append((load + vec + 2, "ldy #>K_DONE"))

    asm = os.path.join(work, "ventry_" + name + ".asm")
    raw = os.path.join(work, "ventry_" + name + ".bin")

    def assemble(at, lines, out):
        with open(asm, "w") as f:
            f.write("; generated by vice_chain.py for %s\n" % os.path.basename(src))
            f.write("!cpu 6510\n!source \"fbchain.inc\"\n        * = %d\n" % at)
            f.write("\n".join(lines) + "\n")
        r = subprocess.run(["acme", "-I", SIL, "-f", "plain", "-o", out, asm],
                           capture_output=True, text=True)
        if r.returncode != 0:
            sys.exit("acme failed:\n" + r.stdout + r.stderr)
        return open(out, "rb").read()

    # every patch is 2 or 3 bytes: its length from its mnemonic
    size = {"jmp": 3, "ldx": 2, "ldy": 2}

    def put_back(a, n):
        out = []
        for k in range(n):
            out += ["        lda #%d" % orig_body[a - load + k], "        sta %d" % (a + k)]
        return out

    code = []
    if not plain_sys:                   # the first instruction, in both cases
        code += put_back(orig, 3)
    code += ["        +chain_armed hand"] + armed + ["        jmp %d" % orig, "hand"]
    for a, line in patches:
        code += put_back(a, size[line[:3]])
    code += ["        jmp %d" % orig] + routines
    # the patches themselves, assembled with the routines' addresses
    tail = ["entry_end"]
    for a, line in patches:
        tail.append("        " + line)
    blob = assemble(end, code + tail, raw)
    plen = sum(size[line[:3]] for _, line in patches)
    entry, pbytes = blob[:-plen], blob[-plen:]
    for a, line in patches:
        n = size[line[:3]]
        body[a - load:a - load + n] = pbytes[:n]
        pbytes = pbytes[n:]
    if zp:      # the fill's first page, after the program's end
        assert end + len(entry) <= 0x0DA9, "cia-int: the entry routine is in its fill"
    if plain_sys:
        body[5:9] = b"%04d" % end
    else:
        assert not any(orig - 2 <= a < orig + 3 for a, _ in patches)
        body[orig - load:orig - load + 3] = bytes([0x4C, end & 255, end >> 8])
    open(dst, "wb").write(img[:2] + bytes(body) + entry)
    print("%s: %s; %s, entry routine %d bytes at $%04x%s%s"
          % (os.path.basename(src),
             "packed" if sfx >= 0 else "store(s) at " +
             ", ".join("$%04x" % (load + i) for i in sites),
             "SYS %d -> %d" % (orig, end) if plain_sys else "JMP at %d" % orig,
             len(entry), end, ", RESTORE" if key is not None or
             (vec is not None and name == "4todcia1") else "",
             ", RAM fill" if zp else ""))


if __name__ == "__main__":
    main()
