import sys,os
S=os.path.dirname(os.path.abspath(__file__))
L='en de fr es pt it ro lt lv sr tr uk ru'.split()
keys={}
for l in open(S+'/keys.txt'):
    i,k=l.rstrip('\n').split('|',1); keys[k]=int(i)
nxt=max(keys.values())+1
add=[]
for f in sys.argv[1:]:
    lines=[l.rstrip('\n') for l in open(f) if l.strip() and not l.startswith('#')]
    assert len(lines)%2==0,f
    for k,t in zip(lines[::2],lines[1::2]):
        parts=[p.strip() for p in t.split(' | ')]
        assert len(parts)==13,(k,len(parts))
        if k in keys: print('exists',k); continue
        keys[k]=nxt; add.append((nxt,k,parts)); nxt+=1
with open(S+'/keys.txt','a') as o:
    for i,k,_ in add: o.write(f'{i}|{k}\n')
for n,lang in enumerate(L):
    with open(f'{S}/tr/{lang}.txt','a') as o:
        for i,_,p in add: o.write(f'{i}|{p[n]}\n')
print('added',len(add))
