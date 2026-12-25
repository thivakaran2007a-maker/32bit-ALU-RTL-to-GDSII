"""Render sampled values 1 ns after each rising edge from the Icarus trace."""
from pathlib import Path
trace=[list(map(int,s.split())) for s in Path("build/trace.txt").read_text().splitlines()][:9]
out=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1010 285" font-family="monospace" font-size="16"><rect width="1010" height="285" rx="12" fill="#10273a"/>']
def label(x,y,s,color="#daf2ff"):
    out.append(f'<text x="{x}" y="{y}" fill="{color}" text-anchor="middle">{s}</text>')
for j,s in enumerate(['Edge (ns)','opcode','a','b','result']): label(61,37+48*j,s)
for i,(_,rst,op,a,b,q) in enumerate(trace):
    x=124+i*97
    label(x+47,37,15+10*i,'#95b5ca')
    for j,val in enumerate([['ADD','SUB','AND','OR','XOR','NOT','SLL','SRL'][op],a,b,q]):
        y=61+j*48
        color='#61efd0' if j==3 else '#78bfee'
        out.append(f'<path d="M{x},{y+16} l6,-16 h84 l6,16 -6,16 h-84 Z" fill="none" stroke="{color}"/>')
        label(x+48,y+22,format(val,'08X') if isinstance(val,int) and val>9999 else val,color)
label(505,264,"10 + 5 captured at 15 ns     →     result = 15 at 25 ns     •     8-digit values are hex")
Path('build/wave.svg').write_text(''.join(out)+'</svg>')
