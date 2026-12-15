import re,sys,os
S=os.path.dirname(os.path.abspath(__file__))
keys={}
for l in open(S+'/keys.txt'):
    i,k=l.rstrip('\n').split('|',1); keys[int(i)]=k
spec=re.compile(r'%[a-zA-Z]')
def q(s): return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
ok=True
for lang in sys.argv[1:]:
    tr={}
    for n,l in enumerate(open(f'{S}/tr/{lang}.txt'),1):
        l=l.rstrip('\n')
        if not l: continue
        i,t=l.split('|',1); i=int(i)
        if i in tr: print(lang,'dup',i); ok=False
        tr[i]=t
    miss=[i for i in keys if i not in tr]
    if miss: print(lang,'missing',miss); ok=False
    for i,k in keys.items():
        t=tr.get(i)
        if t is None: continue
        if spec.findall(k)!=spec.findall(t): print(lang,i,'spec',k,'=>',t); ok=False
        if not t.strip(): print(lang,i,'empty'); ok=False
    inv={v:k for k,v in keys.items()}
    for i,t in tr.items():
        if t in inv and inv[t]!=i and tr.get(inv[t])!=t and not (20<=i<=26 or 69<=i<=75):
            print(lang,i,'collision: value',repr(t),'is Polish key',inv[t],'->',repr(tr.get(inv[t]))); ok=False
    out=['-- Lang_%s.lua | 2026-12-14'%lang,'-- KierO by Tomasz Ortyl / Kreatywny Tomek','-- Tłumaczenie napisów (klucz = polski napis z Main.lua).','TR = TR or {}','TR.%s = {'%lang]
    for i in sorted(keys):
        out.append('    [%s] = %s,'%(q(keys[i]),q(tr[i])))
    out.append('}')
    open(os.path.join(S,'..','..','codea','Lang_%s.lua'%lang),'w').write('\n'.join(out)+'\n')
    print(lang,'written',len(tr))
sys.exit(0 if ok else 1)
