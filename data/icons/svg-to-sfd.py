import os
import subprocess
import sys

sfdFile = sys.argv[1]
directory = sys.argv[2]

svg_files = [f for f in os.listdir(directory) if f.endswith(".svg")]
remaining_files = [f for f in svg_files if not f[:-4].isdigit()]

lastIndex = -1
for f in svg_files:
    name_part = f[:-4]
    if name_part.isdigit():
        lastIndex = max(lastIndex, int(name_part))

index = lastIndex
if len(remaining_files) > 0:
    for filename in remaining_files:
        index += 1

        try:
            os.rename(filename, f"{index}.svg")
        except Exception as e:
            print(f"Error renaming {filename}: {e}")
            exit(1)

font = fontforge.open(sfdFile)
for i in range(index + 1):
    glyph = font.createChar(0x21 + i)
    glyph.clear()

    file = f"{i}.svg"
    if not os.path.isfile(file):
        continue

    glyph.importOutlines(file, "correctdir")
    glyph.addExtrema("only_good_rm")
    glyph.removeOverlap()
    glyph.round()

font.save(sfdFile)

subprocess.run(["xdg-open", sfdFile])
