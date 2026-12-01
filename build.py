"""Build a 68000 job and prepend its QDOS host-file header."""
import argparse
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path

source = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--assembler", default="vasmm68k_mot", help="Path to vasm's Motorola 68000 assembler")
parser.add_argument("--output", type=Path, default=source / "relay_exe", help="Destination QDOS host file")
options = parser.parse_args()
assembler = shutil.which(options.assembler)
if not assembler:
    parser.error("vasmm68k_mot was not found. Use --assembler with its path.")

with tempfile.TemporaryDirectory() as tmp:
    body = Path(tmp) / "relay.bin"
    subprocess.run([assembler, "-m68000", "-Fbin", "-no-opt", "-o", str(body), "relay.asm"],
                   cwd=source, check=True)
    data = body.read_bytes()

# Q-emuLator host-file header. Type 1 marks an executable, and the
# dataspace supplies 2 KiB for the QDOS job stack and the launch arguments.
header = b"]!QDOS File Header" + struct.pack(">HBBII", 15, 0, 1, 2048, 0)
assert len(header) == 30
options.output.write_bytes(header + data)
print(f"Wrote {options.output} ({len(data)} bytes of code/data, 2048 bytes of dataspace)")
