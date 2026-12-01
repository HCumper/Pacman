# Relay Run

Relay Run is a keyboard maze chase for the Sinclair QL. Recover every signal cell in a sector to unlock its uplink, then reach the uplink to advance. The four sectors are Switchyard, Ringworks, Crosslink, and Last Relay. You start with three lives and two freeze pulses. A capture costs a life and sends the runner back to the start of the current sector, with collected cells preserved. The next sector refills your pulses and carries over your remaining lives.

The tracker follows the shortest available route to your current position. The interceptor aims up to four open cells ahead of your heading. A sentry can route around walls and will leave the other sentry's square free.

## Run it

`relay_exe` is a QDOS job for a stock 128 KiB QL with a 68008. In Q-emuLator, attach this folder as microdrive 1. Use the JS ROM, original QL speed, and 128 KiB RAM to reproduce the test configuration. At the SuperBASIC prompt, enter the following command.

```basic
EXEC_W mdv1_relay_exe
```

On a physical QL, transfer the file with a utility that preserves or interprets its QDOS executable header. The native file needs type 1 and a 2,048-byte dataspace. Use the appropriate device prefix in `EXEC_W`. The game uses the full screen and switches to MODE 4 while it runs.

| Key | Action |
|---|---|
| Cursor keys or W A S D | Start and steer. A turn pressed early takes effect at the next available opening. |
| Space | Spend a pulse to freeze both sentries for fourteen turns. Touching a frozen sentry still costs a life. |
| R | Restart at the first sector with all lives and pulses. |
| Q or Esc | Return to SuperBASIC. |

## Rebuild

Use Python 3 and the Motorola-syntax build of vasm. Pass the assembler path if `vasmm68k_mot` is outside your PATH.

```powershell
python .\build.py --assembler C:\tools\vasmm68k_mot.exe
```

`relay.asm` contains the annotated game and QDOS trap calls. `levels.inc` contains the four maps and their starting positions. `art.inc` shows the pixel patterns beside the assembled tile words. `build.py` assembles the position-independent job for the 68000 instruction set and writes `relay_exe` with a Q-emuLator-compatible QDOS header.

The QDOS console reads the keyboard and draws the status text. The maze renderer writes directly to the base QL's MODE 4 screen buffer. It redraws the old actor cells and the new sprites on each move. QDOS frame waits pace the game and yield time to other jobs. [Sinclair QL Software Developer's Guide](https://sinclairql.net/downloads/1984-00_Sinclair_QL_Software_Developers_Guide_by_Tony_Tebby_and_David_Karlin-OCRed-SQPP.pdf)
