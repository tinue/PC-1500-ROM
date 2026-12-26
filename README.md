# Sharp PC-1500 ROM images

This repository holds the ROM images of the Sharp PC-1500 / PC-1500A and
of its two main peripherals: the CE-150 printer/plotter/cassette interface
and the CE-158 RS-232C/Centronics interface. It also holds the tool used to
dump the CE-150 ROM. The layout follows the sibling repository
[PC-1600-ROM](https://github.com/tinue/PC-1600-ROM): one directory per unit
(and per ROM revision) under `dumps/`.

Only the CE-150 ROM was dumped by this project. The PC-1500 system ROMs and
the CE-158 ROM are copies of Jeff Birt's public dumps (see
[Provenance](#provenance)). They are collected here so that every PC-1500 ROM
comes from one place: the emulator
[Calc-U-1600](https://github.com/tinue/Calc-U-1600) fetches them from here, and
the annotated disassemblies are generated from them.

## ROM images

| File | Size | Address | What it is | MD5 |
|---|---|---|---|---|
| [`dumps/a01/PC-1500-A01.BIN`](dumps/a01) | 16 KB | C000H–FFFFH | PC-1500 system ROM, revision A01 (PC-1500 only) | `fbc55a9a8743e619b7709721ff5bcbff` |
| [`dumps/a03/PC-1500-A03.BIN`](dumps/a03) | 16 KB | C000H–FFFFH | PC-1500 system ROM, revision A03 (PC-1500 only) | `4bcf78a6d3d32e2a0349eb2d28987b8d` |
| [`dumps/a04/PC-1500-A04.BIN`](dumps/a04) | 16 KB | C000H–FFFFH | PC-1500 system ROM, revision A04 (PC-1500A and late PC-1500) | `8ebec8b0ef358645df14807c31df7d06` |
| [`dumps/ce150/CE-150.BIN`](dumps/ce150) | 8 KB | A000H–BFFFH (PV = 0) | CE-150 printer/plotter/cassette interface | `eb9aa5156c6849890b137799efc50a4b` |
| [`dumps/ce158/CE-158-LOW.BIN`](dumps/ce158) | 8 KB | 8000H–9FFFH (PV = 1, PU = 0) | CE-158 RS-232C/Centronics interface, low bank | `b5afbe03abd579c36d958ef523a21e40` |
| [`dumps/ce158/CE-158-HIGH.BIN`](dumps/ce158) | 8 KB | 8000H–9FFFH (PV = 1, PU = 1) | CE-158 RS-232C/Centronics interface, high bank | `7f5e2d9a89c20cdf12321093c68fff90` |

The CE-158 has one 16 KB ROM, seen through an 8 KB window: PU selects the
bank. The two banks are kept as separate files because each is a program of
its own, assembled at 8000H. Joined (low bank first) they give the complete
ROM image, MD5 `aa952878fb29da4844791d95185649ca`:

```sh
cat dumps/ce158/CE-158-LOW.BIN dumps/ce158/CE-158-HIGH.BIN > CE-158.ROM
```

## Module files

| File | Size | Address | What it is |
|---|---|---|---|
| [`modules/CE-502B.card.yaml`](modules/CE-502B.card.yaml) | 16 KB ROM | 0000H–3FFFH (Y0) | CE-502B Statistics program module, as a Calc-U module definition (`format-version: 1`) with its ROM bytes |
| [`modules/CE-157.card.yaml`](modules/CE-157.card.yaml) | 4 KB RAM, 4 KB ROM | ROM 8000H–8FFFH (PV = 0); RAM on S1, S2 | CE-157 kana module, as a Calc-U module definition with its ROM bytes (MD5 of the 4 KB ROM: `785c42ec004646149195b64f753de429`) |

Calc-U fetches the module definition from here like a ROM image.

## Disassemblies

[`disasm/`](disasm) holds an annotated disassembly of every dump, at the same path with
`.asm` (`dumps/a04/PC-1500-A04.BIN` → `disasm/a04/PC-1500-A04.asm`). All of them reassemble
byte-identical with cuasm. [`disasm/README.md`](disasm/README.md) describes what each
ROM contains, how to reassemble it, and what changed between A01, A03 and A04
([`disasm/PC-1500-A0x-Revision-Differences.md`](disasm/PC-1500-A0x-Revision-Differences.md)).

## Provenance

| File | Source |
|---|---|
| `dumps/a0x/PC-1500-A0x.BIN` | [Jeff-Birt/Sharp_PC-1500_ROM_Disassembly](https://github.com/Jeff-Birt/Sharp_PC-1500_ROM_Disassembly), `Original_ROMs/PC-1500_A0x.ROM`, commit `5a5f8aa` |
| `dumps/ce158/CE-158-LOW.BIN`, `CE-158-HIGH.BIN` | [Jeff-Birt/Sharp_CE-158](https://github.com/Jeff-Birt/Sharp_CE-158), `CE-158_ROM_SPV_RPU_LOW.bin` / `CE-158_ROM_SPV_SPU_HIGH.bin` (his raw bank dumps), commit `bd6a84a` |
| `dumps/ce150/CE-150.BIN` | Dumped by this project from real hardware, see below |
| `modules/CE-502B.card.yaml` | Bytes: [Jeff-Birt/PC-1500_ROM_Modules](https://github.com/Jeff-Birt/PC-1500_ROM_Modules), `CE-502B_Statistics/CE-502B.bin`, without the 27-byte CE-158 header and the one byte past &3FFF; module definition written for Calc-U-1600 |
| `modules/CE-157.card.yaml` | ROM bytes: dumped by [PockEmul](https://pockemul.com), used with permission; **not verified by this project against a real module**. The ROM's addresses are read from its code and the system ROM's, the RAM's are inferred from the CE-151; module definition written for Calc-U-1600 |

The copied files are byte-identical to their sources. Jeff Birt's
repositories state no license. All images are Sharp Corporation's firmware.

## CE-150 dump

The CE-150 ROM (&A000-&BFFF) was captured directly from a PC-1500A with a
CE-150 and a CE-158X (Jeff Birt's modern CE-158 replacement) both attached,
over the CE-158X's USB serial port (labeled **U1**).

| File | What it is |
|---|---|
| `dumper/ce150-capture.asm` | LH5801 assembly source for the capture routine (cuasm, `.machine pc1500`: `sde put` and Calc-U-1600's Load Program… take it as it stands) |
| `dumper/ce150-capture.bin` | Assembled machine-language binary, ready to load at `&112` |
| `dumper/ce150-capture.bas` | On-device BASIC driver: runs the capture, prints the checksum, exports it |
| `dumper/ce150-capture-test.pc1500a` | Calc-U-1600 preset -- capture-logic-only regression test, see below |
| `dumps/ce150/CE-150.BIN` | The CE-150 ROM dump, 8192 bytes |

### Verification

The check made during capture: the 16-bit additive sum computed on the
PC-1500A itself (`CALL &112, N`, printed by `ce150-capture.bas` before
sending) and the 16-bit sum of the 8192 bytes received on the PC
agree -- both `0x9339`.

Calc-U-1600 fetches this dump as its `CE-150.ROM`; see "Emulator
verification" below.

### How the dump was made

#### 1. Assemble `dumper/ce150-capture.asm`

The assembler is [cuasm](https://github.com/tinue/Calc-U-Asm). If you already have
`dumper/ce150-capture.bin`, this step can be skipped.

```sh
cd dumper
cuasm --raw ce150-capture.asm      # -> ce150-capture.bin (--sym: the symbol table)
cuasm ce150-capture.asm            # -> ce150-capture.ce158.bin, the CE-158 file (.machine pc1500)
```

Step 4's `sde put dumper/ce150-capture.asm` assembles the source itself, so neither file is needed for it.

#### 2. Why a 16k memory module, and why `&112`

CE-150's 8KB ROM doesn't fit in the PC-1500A's ~1KB machine-language area
(&7C01-&7FFF), let alone the plain PC-1500's -- so this requires **a
PC-1500 or PC-1500A with a 16k memory module at &0000** (e.g. CE-1638/
CE-163F/CE-163X). `.org 0x112` is the code's load address; it already
accounts for the 197-byte BASIC reserve plus that module's own firmware
reserve (this exact offset appears as a worked example in
`PC-1600-Ref/Firmware/PC-1500-System-Variables.md`: `NEW &112 ;
protect first 112 bytes from BASIC` -- confirmed against a real CE-163F: its
own bootstrap firmware patches `BASPRG_ST`/`BASPRG_END`/`BASPRG_EDT` to
`&0112` once at boot, i.e. it performs the equivalent of `NEW &112` in
software). Layout, from the assembled `.sym`:

| Symbol | Address | Meaning |
|---|---|---|
| `CAPTURE` | `&112` | Entry point -- `CALL &112, N` |
| `BUFFER` | `&166` | 8192-byte captured ROM image (`&166`-`&2165`) |
| end of block | `&2166` | First byte free for BASIC -- `NEW &2166` |

#### 3. CE-150 and CE-158X are both attached the whole time

Both place their own system ROM in the same &8000-&BFFF window
(`PC-1600-Ref/Peripherals/PC-1500-CE-150-Hardware.md`,
`PC-1600-Ref/CPU/LH5801-PU-PV-Signals.md`), but real PC-1500 peripherals
daisy-chain through a pass-through connector, and CE-150/CE-158X were
attached simultaneously for this dump -- **no module swap between capture
and export.** `LH5801-PU-PV-Signals.md` §4: "PV selects which is visible when both
are connected." `CAPTURE` forces PV=0 to read CE-150's ROM (see next
point); BASIC's own PV-banking (the system ROM's &E234 routine, called
automatically around every access to a peripheral's BASIC-extension token
table) switches PV back to CE-158's side when `SETDEV`/`CSAVE M` dispatch
to it -- `CAPTURE`'s own PV save/restore is careful not to fight with that.

`CAPTURE` saves the system ROM's own PV-byte (&79D0), forces PV=0 for the
ROM read, and restores it before returning -- the documented safe pattern
(`LH5801-PU-PV-Signals.md` §7), not a bare `RPV` left in place. PV=0 is required:
confirmed directly against Calc-U-1600's own `Ce150Card`
(`products/calc-u-1600/core/Connector/Ce150Card.hpp`), whose ROM read is gated `!a.pv`.

#### 4. Load the program and driver onto the PC-1500A

```
NEW &2166
```
(protects code + buffer). Then, on the device, `SETDEV U1,CI,CO` then
`CLOADM`; on the PC:
```sh
sde put dumper/ce150-capture.asm
```
(`sde` assembles the source with cuasm and sends it with its CE-158 header, load address
`&112`; `sde put --start-address 0112 dumper/ce150-capture.bin` sends the assembled binary
instead.)
Then on the device `CLOAD`; on the PC:
```sh
sde put dumper/ce150-capture.bas
```

#### 5. Run it and capture the ROM

There is no ML-callable CE-158 byte-send routine anywhere in this project's
corpus -- CE-158's RS-232C support is exposed only as BASIC command-table
extensions (`SETCOM`/`SETDEV`/`CSAVE`/`CSAVE M`/`PRINT#`), auto-selected via
PV when the interpreter dispatches those tokens. `ce150-capture.bas` uses
`CSAVE M address1,address2` (`Sharp-BASIC-Ref/CE-150-Reference.md`),
which with `SETDEV CO` declared is redirected over RS-232C instead of
cassette -- independently confirmed working end to end in
Sharp-Data-Exchange's `docs/Manual.md` (`sde get` of a PC-1500's `CSAVE M`).

On the PC, start the receiver **before** running the BASIC program (the
PC-1500 doesn't buffer -- `ce150-capture.bas`'s own `INPUT A$` pause right
before `CSAVE M` gives time to do this):

```sh
sde get --device pc1500 --format binary --skip-header dumps/ce150/CE-150.BIN
```

`--skip-header` leaves the CE-158 serial header out, so the file is the bare 8192-byte
ROM. Its 16-bit additive sum:

```sh
python3 -c 'import sys; print(hex(sum(open(sys.argv[1],"rb").read()) & 0xFFFF))' dumps/ce150/CE-150.BIN
```

On the device, `RUN` `ce150-capture.bas`: it captures, prints the checksum
(compare against the sum computed on the PC -- they should match,
confirmed above), then waits for Enter before sending.

### Emulator verification (capture logic only)

`dumper/ce150-capture-test.pc1500a` runs the capture on Calc-U-1600: a PC-1500A with
the CE-150 (`printer: CE-150`, whose ROM, Calc-U-1600's `roms/CE-150.ROM`, is fetched from
`dumps/ce150/CE-150.BIN` above and read at &A000-&BFFF with PV=0 --
`products/calc-u-1600/core/Connector/Ce150Card.hpp`) and a CE-163F in slot 1. It loads
`ce150-capture.bin` at &112, types `CALL&112,N` and `PRINT N`, and expects `-27847`: the
checksum `0x9339` as BASIC's signed 16-bit `N`. The preset passes with a CE-1638 in
slot 1 as well.

It runs on Calc-U's harness, `calcu --product c1600` (Calc-U's `docs/formats/harness.md`;
built as the target `calcu` of a Calc-U build tree, see `products/calc-u-1600/CLAUDE.md`):

```sh
cd dumper
calcu --product c1600 preset ce150-capture-test.pc1500a
```

Exit status 0 means the display showed the checksum; on a mismatch the reply is
`refused: … Expected -27847; the display shows …` and the exit status is 1.
