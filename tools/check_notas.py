"""Las notas C y L de un modulo que no caen en el principio de ninguna instruccion del listado (se pierden).

Uso: check_notas.py <listado.asm> <notas>
"""
import re,sys
asm,notes=sys.argv[1:3]
ins=set()
for ln in open(asm,encoding='utf-8'):
    m=re.match(r'^\t\S.*?\t+;([0-9a-f]{4})\b',ln)
    if m: ins.add(int(m.group(1),16))
for ln in open(notes,encoding='utf-8'):
    t=ln.split()
    if len(t)>1 and t[0] in ('C','L') and t[1].startswith('0x'):
        a=int(t[1],16)
        if a not in ins: print('fuera de instruccion:',ln.strip()[:100])
