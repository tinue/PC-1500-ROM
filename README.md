# Sharp PC-1500 ROM images

This repository holds the ROM images of the Sharp PC-1500 / PC-1500A and
of its two main peripherals: the CE-150 printer/plotter/cassette interface
and the CE-158 RS-232C/Centronics interface. It also holds a program that
dumps such ROMs from a real PC-1500. The layout follows the sibling repository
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

## Dumping a ROM

`dumper/rom-dump.bas` dumps any ROM a PC-1500 or PC-1500A can read: keyword ROMs and peripheral
ROMs at &8000-&BFFF with every setting of PV and PU, and program modules at &0000-&3FFF. It also dumps memory
in ME1, such as a RAM disk. It sends the bytes to a computer through a CE-158X.

| File | What it is |
|---|---|
| `dumper/rom-dump.bas` | The program; the only file the PC-1500 needs |
| `dumper/rom-dump.asm` | Source of the copy routine in its DATA lines |
| `dumper/rom-dump-check.sh` | Checks that the DATA lines match the source (needs [cuasm](https://github.com/tinue/Calc-U-Asm)) |
| `dumper/rom-dump-test.pc1500a` | Calc-U-1600 preset: copies the CE-150's ROM and checks the sum |

### What you need

- A PC-1500 with extra RAM, or a PC-1500A. The program takes 2 KB and needs 2 KB more; it uses all the
  RAM that is free. If the ROM doesn't fit, it goes over in several files.
- A CE-158X, connected to the computer by its USB port **U1**, with its switch on E or F.
- [`sde`](https://github.com/tinue/Sharp-Data-Exchange) on the computer.

Switch the PC-1500 off before you plug anything in or out.

### 1. Load the program

This replaces the program in the PC-1500. In PRO mode, type `NEW`, then:

```
SETDEV U1,CI,CO
CLOAD
```

On the computer:

```sh
sde put -d pc1500 dumper/rom-dump.bas
```

### 2. Find the ROM

Switch to RUN mode, type `RUN` and choose `1`. ENTER moves on to the next line. The scan shows each 8 KB
half of &8000-&BFFF for the four settings of PV and PU, with its 16-bit sum, and before it the keyword
tables found there:

```
A000 TABLE 14 BAJIC1
PV1 PU0 A000-BFFF 88D2
```

- **The same sum with PU 0 and PU 1:** the ROM doesn't look at PU. One dump is enough.
- **`EMPTY`:** all bytes tested were the same. Where no ROM answers, the bus may also give other values,
  so a sum without a table is not proof of a ROM.
- **Known ROMs:** the CE-150 is at A000-BFFF with PV 0, sum `9339`. A CE-158 is at 8000-9FFF with PV 1,
  sum `2299` with PU 0 and `4CB4` with PU 1; a CE-158X has other sums.

A keyword's token also tells where its ROM is: high byte E0-E7 is page 8000, 8800, … B800 with PV 0, E8-EF
the same pages with PV 1.

### 3. Dump it

Choose `2` and enter ME (`0` for a ROM found by the scan), PV, PU, and the first and last address as four hex digits, e.g. `A000` and `BFFF`.
Whole 256-byte pages are copied, twice; `TWO READS DIFFER` means bad contact or no ROM. Write down the sum
the program shows, and press ENTER. Then start the receiver, **before** the last ENTER on the PC-1500:

```sh
sde get -d pc1500 -f binary --skip-header rom.bin
```

Compare the sum of what arrived:

```sh
python3 -c 'import sys; print("%04X" % (sum(open(sys.argv[1],"rb").read()) & 0xFFFF))' rom.bin
```

If a transfer fails, answer `Y` to send the block again. After a BREAK, `DEF` `S` in RUN mode sends it again.
For several blocks, use a new file name each time and join the files in order with `cat`.

### Memory in ME1

Enter `1` for ME. The scan doesn't look at ME1, so you have to know the addresses. Dump only ranges that hold
memory: ME1 is also where the I/O chips are, and reading an I/O register can change its state.

Example: a RAM disk of 128 KB in four banks of 32 KB, each at 0000-7FFF, selected by PV and PU. Dump `0000` to
`7FFF` four times, with PV/PU 0/0, 0/1, 1/0 and 1/1. A bank doesn't fit into the free RAM, so it goes over in
two or more files.

### ROMs that collide with the CE-158X

The CE-158X's ROM answers at 8000-9FFF with PV 1. To dump another ROM from there, copy it without the
CE-158X: at `START SDE GET`, press BREAK, switch off, plug the CE-158X in, switch on, and press `DEF` `S`. The
copy stays in RAM. Don't type `RUN`, which clears the variables. This way has not been tried on real hardware.

### Limits

- The program doesn't switch a module's own bank latch. If a module has one, set the bank first and dump
  once for each bank.
- The scan covers ME0 only.

### How it works

`CSAVE M` can't read a ROM that answers with PV 1: the command runs from a ROM in the same window, and the
system ROM sets PV for it. So a machine code routine copies the ROM to RAM first, with interrupts off, because
the interrupt handler sets PV back too. `CSAVE M` then sends the copy.

### Tests

On Calc-U-1600, with an ordinary CE-158 (`SETDEV CI,CO` in place of `SETDEV U1,CI,CO`), these dumps arrived
identical to the ROM image: the CE-158's high bank, and a test ROM at A000-BFFF with PV 1, in one block and in
three. So did four test images of 32 KB at 0000-7FFF in ME1, one for each setting of PV and PU, in two blocks each.
An earlier version, for ME0 only, has dumped an 8 KB EPROM and an 8 KB RAM on a real PC-1500; ME1 has not yet been
tried on real hardware. The preset repeats the copy of the CE-150's ROM, without sending:

```sh
cd dumper
./rom-dump-check.sh
calcu --product c1600 preset rom-dump-test.pc1500a
```

## CE-150 dump

The CE-150 ROM was dumped from a real PC-1500A with a CE-150 and a CE-158X attached, with the predecessor of
`rom-dump.bas` (`dumper/ce150-capture.*`, in the git history up to commit `beab861`). The sum computed on the
PC-1500A and the sum of the bytes received agree: `0x9339`. Calc-U-1600 fetches this dump as its
`CE-150.ROM`.
