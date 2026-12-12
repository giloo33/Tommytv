import sys, math
from PIL import Image, ImageDraw, ImageFont
P=sys.argv[1]; CARDS=sys.argv[2]; OUT=sys.argv[3]
W,H=1024,500
bg=Image.open(P+'/stadium_bg_02.jpg').convert('RGB').resize((1024,576),Image.LANCZOS)
img=bg.crop((0,40,1024,540)).convert('RGBA')
ov=Image.new('RGBA',(W,H),(0,0,0,0)); d=ImageDraw.Draw(ov)
for y in range(0,240):
    d.line([(0,y),(W,y)],fill=(5,8,25,int(160*(1-y/240))))
img=Image.alpha_composite(img,ov)
def load(name,scale=2,flip=False,rot=0):
    im=Image.open(P+'/'+name).convert('RGBA'); im=im.crop(im.getbbox())
    im=im.resize((max(1,int(im.width*scale)),max(1,int(im.height*scale))),Image.NEAREST)
    if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
    if rot: im=im.rotate(rot,resample=Image.NEAREST,expand=True)
    return im
def put(im,cx,cy):
    img.alpha_composite(im,(int(cx-im.width/2),int(cy-im.height/2)))
def actor(name,x,feet,enemy=False,scale=2):
    global img
    im=load(name,scale,enemy)
    sh=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(sh).ellipse([x-im.width*.33,feet-6,x+im.width*.33,feet+5],fill=(0,0,0,120))
    img=Image.alpha_composite(img,sh)
    img.alpha_composite(im,(int(x-im.width/2),int(feet-im.height)))
# (sprite,x,feet,enemy,scale)
cast=[
 ('sebix_throw_02.png',55,330,0,2),('franco_throw_01.png',150,318,0,2),('ojciec_punch_01.png',95,395,0,2),
 ('anna_punch_02.png',205,372,0,2),('krak_punch_01.png',290,340,0,2),('szajba_punch_02.png',375,318,0,2),
 ('izzy_punch_01.png',400,392,0,3),
 ('pala_dmg_02.png',520,388,1,2),('zomotarcza_hit_01.png',470,322,1,2),('london_hit_02.png',600,335,1,2),
 ('bolo_punch_02.png',690,372,1,2),('zomo1_hit_01.png',770,322,1,2),('szczur_punch_02.png',860,360,1,2),
 ('pavel_throw_02.png',955,330,1,2),('ethan_punch_01.png',935,400,1,2),
]
cast.sort(key=lambda c:c[2])
for n,x,f,e,s in cast: actor(n,x,f,bool(e),s)
# efekty walki
put(load('blood_02.png',2),470,300)
put(load('blood_03.png',2,True),452,360)
put(load('blood_01.png',1.6),515,262)
put(load('blast_02.png',1.5),790,232)
put(load('bootle_new_01.png',0.9,rot=-55),318,222)
put(load('bootle_new_01.png',0.9,rot=40),880,232)
# karty: wachlarz na dole
names=['goat','dmgx2','resp3','hpx2','skinny']
cw=92
cards=[]
for i,n in enumerate(names):
    c=Image.open(f'{CARDS}/{n}.png').convert('RGBA')
    ch=int(c.height*cw/c.width); c=c.resize((cw,ch),Image.LANCZOS)
    b=Image.new('RGBA',(cw+6,ch+6),(0,0,0,255)); b.alpha_composite(c,(3,3))
    a=(i-2)*-6
    r=b.rotate(a,resample=Image.BICUBIC,expand=True)
    sh=Image.new('RGBA',r.size,(0,0,0,0)); ImageDraw.Draw(sh).rectangle([0,0,r.width,r.height],fill=(0,0,0,0))
    cx=512+(i-2)*100; cy=420+abs(i-2)**1.6*8
    # cien
    shadow=Image.new('RGBA',(W,H),(0,0,0,0))
    m=r.split()[3].point(lambda v:int(v*0.5))
    blk=Image.new('RGBA',r.size,(0,0,0,255)); blk.putalpha(m)
    shadow.alpha_composite(blk,(int(cx-r.width/2)+5,int(cy-r.height/2)+7))
    img=Image.alpha_composite(img,shadow)
    img.alpha_composite(r,(int(cx-r.width/2),int(cy-r.height/2)))
# logo
lg=Image.open(P+'/logo_gry_uk.png').convert('RGBA')
lw=420; lg=lg.resize((lw,int(lg.height*lw/lg.width)),Image.LANCZOS)
img.alpha_composite(lg,(48,22))
F=P+'/vcrfont.ttf'
def txt(s,x,y,size,col,anchor='ra'):
    f=ImageFont.truetype(F,size); dd=ImageDraw.Draw(img)
    for dx,dy in [(-3,0),(3,0),(0,-3),(0,3),(-3,-3),(3,3),(-3,3),(3,-3),(4,5)]:
        dd.text((x+dx,y+dy),s,font=f,fill=(0,0,0,255),anchor=anchor)
    dd.text((x,y),s,font=f,fill=col,anchor=anchor)
txt("THEY TOOK YOUR PRIDE.",976,40,38,(255,255,255,255))
txt("TAKE IT BACK!",976,86,50,(235,25,35,255))
txt("ROGUELIKE DECK BUILDER",976,150,26,(255,214,40,255))
img.convert('RGB').save(OUT)
