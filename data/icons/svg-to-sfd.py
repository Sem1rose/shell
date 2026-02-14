import os
import subprocess
import sys

sfdFile = sys.argv[1]
directory = sys.argv[2]

fontFile = "../fonts/iconFont.ttf"
svgFiles = [f for f in os.listdir(directory) if f.endswith(".svg")]
remainingFiles = [f for f in svgFiles if not f[:-4].isdigit()]

lastIndex = -1
for f in svgFiles:
    name = f[:-4]
    if name.isdigit():
        lastIndex = max(lastIndex, int(name))

index = lastIndex
if len(remainingFiles) > 0:
    for filename in remainingFiles:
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
font.generate(fontFile, flags=("round"))

subprocess.run(["fontforge", fontFile])
