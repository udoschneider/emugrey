# Testing in Hatari

How to use `emutos/test/run.sh`, ready-made key sequences, and the traps that cost time.
Used with Hatari 2.6.1. The header of `run.sh` lists all keys and variables.

## What the check does

`run.sh` boots a disk image without a window, sends keys, records about 72 frames and dumps the hidden screen.
`check.py` then calculates the three screens and compares every frame pixel by pixel. "0 wrong" is what counts.

- **order True:** the three screens came in turn. "not visible" is normal when there are no grey pixels.
- It proves that the picture matches the hidden screen, not that the program drew the right thing. Look at the PNG too.
- How it looks to the eye, flicker above all, can only be judged on a real SM124.

## Needed, but not in the repository

| What | Where | If it is gone |
| --- | --- | --- |
| Official EmuTOS ROM as `TOS=` | `emutos/out/official/etos256uk.img` | `emutos-256k-1.4.zip`, https://sourceforge.net/projects/emutos/files/emutos/1.4/ |
| Our builds | `emutos/out/{prg,rom}-{us,uk,de}/` | `emutos/build.sh`, see `emutos/README.md` |
| Build container | podman image `emugrey-emutos` | `podman build`, see `emutos/README.md` |
| Programs for the disk image | `poc/hdimage/files/` | `test_programs.md` lists the sources |

## Recipes

From the project folder:

```sh
export TOS=$PWD/emutos/out/official/etos256uk.img OUT=/tmp/t      # any folder for results
D=$PWD/poc/hdimage/out/greyhd-grey6.img                           # has EMUTOS.PRG in AUTO
BOOTKEYS=2 emutos/test/run.sh $OUT guide $D "al35 au24 @1 ad6 ai1 @3 ar24 ad16 ai1 @3 :GREZ4.IMG @1 28 @3" 10
```

| Case | Keys | Start |
| --- | --- | --- |
| 1stGuide shows GREY4.IMG | as above | desktop |
| COPS / XControl from the Desk menu | `al35 au24 @1 ad8 ai1 @4` / `al35 au24 @1 ad10 ai1 @4` | desktop |
| Texel, open and scroll | `28 ^24 :HAUSHALT.TXL 28 @5 28 @2 ar38 ad21 ai1 @2` | autostart |
| Texel, edit | `28 ^24 :BALMER.TXL 28 @4 28 @2 :123 28 @2` | autostart |
| Kandinsky, open; then delete all | `28 28 28 ^23 :FARBTEST.GEM 28 @3 28 @4`; add `^30 @2 83 @3` | autostart |
| Text console with DIR | `^21 @2 :dir 28 @1`, with `CURSOR=4,row`; after three DIR on `greyhd-grey6.img` the row is 15 | desktop |
| Switching patterns: `emutos/test/GREYSET.PRG`, keys in `greyset.c` | `m ar30 ad20 @1 3 @2` with `SCHEME=3`: switches while the pointer moves, ends with 3 | autostart |
| Accessory in Kandinsky, button A | Kandinsky as above without deleting, then `al35 au24 @1 ad6 ai1 @2 ar44 ad37 ai1 @3`, `SCHEME=7`; the disk must have no other accessory | autostart |
| Start screen, held | `hold @3`, 0 seconds wait | - |
| Speed test | none, 22 seconds wait | autostart |

**Autostart:** pass an `EMUDESK.INF` as second argument of `poc/hdimage/build.sh`, with one line:

```sh
printf '#Z 01 C:\\TEXEL\\TEXEL.PRG@\r\n' > /tmp/tx.inf      # KANDINSK\KNDENGL.APP, GREYTEST\GREYSPD.PRG
EMUTOS=$PWD/emutos/out/prg-de/emutosde.prg poc/hdimage/build.sh /tmp/tx.img /tmp/tx.inf
```

**Testing a ROM:** `TOS=` the ROM, and a disk built with `PARK_EMUTOS=1`. Otherwise the disk's EmuTOS takes over.

**Floppy:** there are again two start screens, so use `BOOTREP=120`. Give 1 MB of zeros as disk image (`truncate -s 1M`), and `--disk-a file.st` after the wait time.

**Pictures for the README:** `KEEP_RAW=1`, then `docs/mkimages.py`.

## Traps

- **Which EmuTOS is on the disk?** `project/lessons.md` § "Check which build is on the test disk before blaming the code".
- **`SCHEME` must match `BOOTKEYS`.** With an EMUTOS.PRG on the disk there are two start screens; keys that only reach the
  first one leave the second at scheme 2. Raise `BOOTREP` if needed.
- **Few wrong pixels do not mean a local fault.** With the wrong scheme only the grey pixels differ. In Texel that is about
  1300, in 1stGuide about 50,000.
- **128 wrong pixels in one 8x16 cell** are the blinking text cursor: set `CURSOR` to its column and row.
- **Wrong pixels only around the pointer or a button:** the program was still drawing, or the pointer moved between the
  recording and the dump. Wait longer.
- **Y and Z.** With the UK ROM and the German program type Z for Y (`GREZ4.IMG`). With one of our ROMs alone, or the English
  programs, type the real name.
- **`keypress`:** a single character is that character, more digits are a scan code. `08` and `09` fail (read as octal).
- **Hatari 2.6.1 has no command to move the mouse.** `run.sh` uses EmuTOS's own keys: Alt+arrow moves 8 pixels, Alt+Insert
  clicks, `D,l20,u10` drags. The pointer starts at 320,200.
- **Not more than about 5 emulators at once** on 6 cores. Ten made programs miss their time and look broken.
- **Keys go to the top window.** With our accessory on top, Kandinsky gets no Control+Q; click on its window first.
- **`BOOTKEYS` may reach the program** if it starts quickly. Leave them out with an EmuTOS that has no start choice.
- **PASS with the wrong program:** a plain desktop also passes. Look at the picture to see that the program had started.
- **A test must be able to fail.** The first desktop tests passed because the mouse had not moved at all.
- **`--vsync on`** when watching by eye, or the greys flicker irregularly.
- **`--vdi-planes 2` is no substitute** for our driver: Texel's WDIALOG crashes EmuTOS there, probably through nested VDI calls.

## Looking into memory

Commands for the running emulator go to Hatari's FIFO, as `run.sh` does:

- `hatari-debug m b $ff8e20-$ff8e23` prints memory to the log. In `run.sh`, `reg` does this for the Mega STE speed register.
- `hatari-debug savebin <file> <address> <length>` saves memory; `$` marks hexadecimal numbers.
- Addresses of variables are in `emutos.map` beside each build. This was used successfully with a ROM (`grey_palette`).
  If an address seems wrong, dump the first megabyte and search for known content, e.g. `0fff 0aaa 0555 0000` for the
  default palette.
- STE colours have the lowest bit of each digit in bit 3: `$666` is brighter (12 of 15) than `$999` (3 of 15). Value = `(n & 7) * 2 + (n >> 3)`.
