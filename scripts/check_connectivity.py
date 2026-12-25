"""ALU32 flat GDS wiring check against routed Verilog using DEF placement and LEF pin locations."""
import re, sys
from pathlib import Path
from collections import defaultdict, Counter
import klayout.db as k

def require(ok,msg):
    if not ok: raise SystemExit("FAIL "+msg)

def read(path):
    return Path(path).read_text()

d=read("physical_design/alu32_filled.def")
v=read("synth/alu32_routed.v")
lef=read("lib/NangateOpenCellLibrary.macro.mod.lef")
l=k.Layout()
l.read(sys.argv[1] if len(sys.argv)>1 else 'gds/alu32_filled.gds')
t=l.top_cell()
require(t.name=='alu32','wrong top')
scale=1/(l.dbu*int(re.search(r'UNITS DISTANCE MICRONS (\d+)',d)[1]))
def pos(n): return round(int(n)*scale)
def um(n): return round(float(n)/l.dbu)
locations={}
for inst,master,x,y,ori in re.findall(r'^\s*- (\S+) (\S+) .*?PLACED \( (\d+) (\d+) \) (N|FS) ;',d.split('END COMPONENTS')[0],re.M):
    locations[inst]=(master,k.Trans(0,ori=='FS',pos(x),pos(y)+(um(1.4) if ori=='FS' else 0)))
require(len(locations)==int(re.search(r'COMPONENTS (\d+)',d)[1]),'placement count')
actual=Counter((i.cell.name,str(i.trans)) for i in t.each_inst() if not i.cell.name.startswith('VIA_'))
expected=Counter((m,str(tr)) for m,tr in locations.values())
require(actual==expected,'mismatch in placed cells '+str(list((actual-expected).items())[:3]))
cells={name:(m,dict(re.findall(r'\.(\w+)\(([^)]+)\)',body))) for m,name,body in re.findall(r'^\s*([A-Z]\w+) (\w+) \((.*?)\);',v,re.M|re.S)}
require(set(cells)=={n for n,(m,_) in locations.items() if not m.startswith('FILLCELL_')},'Verilog instance mismatch')
print(len(cells),'non-filler instances,',len(locations)-len(cells),'fillers')
# Verify the standard-cell geometry independently of the routed metal check.
lib=k.Layout()
lib.read('lib/NangateOpenCellLibrary.gds')
require(lib.dbu==l.dbu,"library unit mismatch")
masters={m for m,tr in locations.values()}
for m in sorted(masters):
    src=lib.cell(m)
    dst=l.cell(m)
    require(src is not None and dst is not None,m)
    for n in range(1,24):
        a=k.Region(src.begin_shapes_rec(lib.layer(n,0)))
        b=k.Region(dst.begin_shapes_rec(l.layer(n,0)))
        require((a^b).is_empty(),f"{m} differs on {n}/0")
print(len(masters),"standard-cell masters match the library on layers 1-23 datatype 0")
pins=defaultdict(dict)
for m,body in re.findall(r'^MACRO (\w+)\s+(.*?)^END \1\s*$',lef,re.M|re.S):
    for pin,port in re.findall(r'^  PIN (\w+)\s+(.*?)^  END \1\s*$',body,re.M|re.S):
        rects=[]
        for layer,geom in re.findall(r'LAYER metal(\d+) ;([^L]+)',port):
            for rect in re.findall(r'RECT ([^;]+);',geom):
                box=k.Box(*map(um,rect.split()))
                rects.append((int(layer),box.center()))
        pins[m][pin]=rects
t.flatten(-1,False)
ex=k.LayoutToNetlist(k.RecursiveShapeIterator(l,t,[]))
layers={}
for n in range(11,24):
    layers[n]=ex.make_polygon_layer(l.layer(n,0),'L'+str(n))
    ex.connect(layers[n])
    if n>11: ex.connect(layers[n-1],layers[n])
ex.extract_netlist()
groups=defaultdict(set)
reverse=defaultdict(set)
errors=[]
def probe(net,pin,layer,pt):
    found=ex.probe_net(layers[9+2*layer],pt)
    if found is None:
        errors.append(('missing',net,pin,str(pt)))
        return
    ident=found.cluster_id
    groups[net].add(ident)
    reverse[ident].add(net)
for inst,(m,tr) in locations.items():
    master,ns=cells.get(inst,(m,{}))
    require(m==master and 'VDD' in pins[m] and 'VSS' in pins[m],m)
    ns.update(VDD='VDD',VSS='VSS')
    for pin in pins[m]:
        if pin not in ns: ns[pin]='OPEN_'+inst+'_'+pin
    for pin,net in ns.items():
        require(pins[m].get(pin),m+'/'+pin)
        for layer,p in pins[m][pin]:
            probe(net,inst+'/'+pin,layer,tr*p)
ports=set()
for name,net,body in re.findall(r'^    - (\S+) \+ NET (\S+) (.*?);',d.split('END PINS')[0],re.M|re.S):
    x,y=re.search(r'(?:FIXED|PLACED) \( (\d+) (\d+) \) N',body).groups()
    require(name==net,name)
    ports.add(name)
    shapes=re.findall(r'LAYER metal(\d+) \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)',body)
    require(shapes,'no port geometry '+name)
    for layer,a,b,c,e in shapes:
        probe(net,name,int(layer),k.Point(pos(x)+(pos(a)+pos(c))//2,pos(y)+(pos(b)+pos(e))//2))
require(len(ports)==103,'port count')
require(ports.issubset(groups),"missing port probes")
opens=[(n,ids) for n,ids in groups.items() if len(ids)>1]
shorts=[(i,ns) for i,ns in reverse.items() if len(ns)>1]
print(len(ports),'ports,',len(groups),'expected groups with probes')
for kind,items in [('missing probes',errors),('split nets',opens),('shorts',shorts)]:
    print(kind,len(items),str(items[:3])[:360])
require(not (errors or opens or shorts),'inspect discrepancies')
print('PASS metal connectivity at sampled pins only. Transistor LVS remains pending.')
