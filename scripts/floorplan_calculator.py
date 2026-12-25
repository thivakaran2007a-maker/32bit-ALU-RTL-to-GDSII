import math
import re
from pathlib import Path

# Read synthesis report
report = Path("reports/nangate45_synthesis.log")
text = report.read_text()

# Extract standard-cell area
matches = re.findall(
    r"Chip area for module.*?:\s*([\d.]+)",
    text
)

if not matches:
    raise SystemExit("Chip area not found in synthesis report")

cell_area = float(matches[-1])

if cell_area <= 0:
    raise SystemExit("Invalid standard-cell area")

print("====================================")
print("       FLOORPLAN CALCULATOR")
print("====================================")

print(f"Standard-cell area = {cell_area:.3f} um^2")

utilizations = [40, 50, 60]

for utilization in utilizations:

    core_area = cell_area / (utilization / 100)

    width = math.sqrt(core_area)
    height = width

    whitespace = core_area - cell_area

    print("\n------------------------------------")
    print(f"Utilization = {utilization}%")
    print(f"Core area   = {core_area:.3f} um^2")
    print(f"Width       = {width:.3f} um")
    print(f"Height      = {height:.3f} um")
    print(f"Whitespace  = {whitespace:.3f} um^2")

print("\n====================================")