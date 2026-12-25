import pya
import os
import re

print("===================================")
print("  ALU32 GDSII GENERATION")
print("===================================")

# Input files
tech_file = "lib/FreePDK45.lyt"
tech_lef = "lib/NangateOpenCellLibrary.tech.lef"
cell_lef = "lib/NangateOpenCellLibrary.macro.mod.lef"
cell_gds = "lib/NangateOpenCellLibrary.gds"
def_file = "physical_design/alu32_filled.def"

# Output file
output_file = "gds/alu32_filled.gds"

# Check input files
for filename in [
    tech_file, tech_lef, cell_lef, cell_gds, def_file
]:
    if not os.path.isfile(filename) or os.path.getsize(filename) == 0:
        raise RuntimeError("Missing or empty file: " + filename)

    print("Found:", filename)

# Load technology
print("\nLoading technology...")

tech = pya.Technology()
tech.load(os.path.abspath(tech_file))

options = tech.load_layout_options

config = options.lefdef_config

config.lef_files = [
    os.path.abspath(tech_lef),
    os.path.abspath(cell_lef)
]

config.read_lef_with_def = False
options.lefdef_config = config

# Read routed DEF
print("Reading routed DEF...")

layout = pya.Layout()
layout.read(def_file, options)

top = layout.cell("alu32")

if top is None:
    raise RuntimeError("Top cell alu32 not found")

print("Top cell:", top.name)

# Read standard-cell GDS
print("Loading standard-cell GDS...")

library = pya.Layout()
library.read(cell_gds)

# Identify standard cells used in the DEF
with open(def_file) as f:
    text = f.read()

section = re.search(
    r"(?ms)^\s*COMPONENTS\s+\d+\s*;(.*?)^\s*END COMPONENTS",
    text
)

if section is None:
    raise RuntimeError("DEF COMPONENTS section missing")

masters = set(
    re.findall(
        r"(?m)^\s*-\s+\S+\s+(\S+)",
        section.group(1)
    )
)

if not masters:
    raise RuntimeError("No standard cells found")

print("Unique standard-cell types:", len(masters))

# Replace LEF abstracts with actual GDS geometry
print("Merging standard-cell geometries...")

for name in sorted(masters):

    target = layout.cell(name)
    source = library.cell(name)

    if target is None:
        raise RuntimeError("Missing DEF cell: " + name)

    if source is None or source.is_empty():
        raise RuntimeError("Missing GDS geometry: " + name)

    target.clear()
    target.copy_tree(source)

    print("Merged:", name)

# Copy only the ALU hierarchy
print("Creating final hierarchy...")

final_layout = pya.Layout()
final_layout.dbu = layout.dbu

final_top = final_layout.create_cell("alu32")
final_top.copy_tree(top)

# Check for empty cells
empty_cells = []

for cell in final_layout.each_cell():
    if cell.is_empty():
        empty_cells.append(cell.name)

if empty_cells:
    raise RuntimeError(
        "Empty cells found: " + str(empty_cells)
    )

# Write GDSII
print("Writing GDSII...")

os.makedirs("gds", exist_ok=True)

final_layout.write(output_file)

# Reopen and verify output
verify = pya.Layout()
verify.read(output_file)

verified_top = verify.cell("alu32")

if verified_top is None or verified_top.is_empty():
    raise RuntimeError("GDSII verification failed")

print("\n===================================")
print("GDSII GENERATION COMPLETED")
print("===================================")

print("Output:", output_file)
print("Top cell:", verified_top.name)
print("Total cell definitions:", verify.cells())
print("Database unit:", verify.dbu)
print("Bounding box:", verified_top.dbbox())
print("File size:", os.path.getsize(output_file), "bytes")