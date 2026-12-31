"""Puts the program and everything it needs from MSYS2 into one folder:
    python tools/bundle.py <pwnger.exe> <lyrebird.exe> <folder of MSYS2> <new folder>"""
import pathlib
import re
import shutil
import subprocess
import sys

program, lyrebird, system, out = map(pathlib.Path, sys.argv[1:])
out.mkdir(parents=True)
shutil.copy(program, out / "pwnger.exe")
shutil.copy(lyrebird, out / "lyrebird.exe")
# A second start finds the open window through this one.
shutil.copy(system / "bin/gdbus.exe", out)


def libraries(file):
    text = subprocess.run([shutil.which("objdump") or "llvm-objdump", "-p", file], check=True, capture_output=True, text=True).stdout
    return re.findall(r"DLL Name: (\S+)", text)


todo, used = [out / "pwnger.exe", out / "gdbus.exe", out / "lyrebird.exe"], set()
while todo:
    for name in libraries(todo.pop()):
        # What MSYS2 does not have belongs to Windows itself.
        found = system / "bin" / name
        if name not in used and found.exists():
            used.add(name)
            todo.append(shutil.copy(found, out))

for part in ("glib-2.0/schemas/gschemas.compiled", "icons/hicolor/index.theme", "icons/Adwaita/index.theme"):
    (out / "share" / part).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(system / "share" / part, out / "share" / part)
shutil.copytree(system / "share/icons/Adwaita/symbolic", out / "share/icons/Adwaita/symbolic")
# The words of GTK itself, for the languages the program speaks.
for po in pathlib.Path(__file__).parent.parent.glob("linux-client/crates/window/po/*.po"):
    for name in ("gtk40.mo", "libadwaita.mo", "glib20.mo"):
        words = system / "share/locale" / po.stem / "LC_MESSAGES" / name
        if words.exists():
            place = out / "share/locale" / po.stem / "LC_MESSAGES"
            place.mkdir(parents=True, exist_ok=True)
            shutil.copy(words, place)
shutil.copytree(system / "share/licenses", out / "licenses")
shutil.copy(pathlib.Path(__file__).parent.parent / "LICENSE", out / "LICENSE.txt")
size = sum(f.stat().st_size for f in out.rglob("*") if f.is_file())
print(f"{len(used)} libraries, {size / 1e6:.0f} MB in all")
