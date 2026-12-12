import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
P=sys.argv[1]; OUT=sys.argv[2]
W,H=1024,500
bg=Image.open(P+'/stadium_bg_02.jpg').convert('RGB').resize((1024,576),Image.LANCZOS)
img=bg.crop((0,56,1024,556)).convert('RGBA')
# darken sky top-right for text
ov=Image.new('RGBA',(W,H),(0,0,0,0)); d=ImageDraw.Draw(ov)
for y in range(0,260):
    a=int(150*(1-y/260))
    d.line([(0,y),(W,y)],fill=(5,8,25,a))
img=Image.alpha_composite(img,ov)
def spr(name,scale=2,flip=False):
    im=Image.open(P+'/'+name).convert('RGBA')
    bb=im.getbbox(); im=im.crop(bb)
    im=im.resize((im.width*scale,im.height*scale),Image.NEAREST)
    if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
    return im
def place(im,cx,feet):
    sh=Image.new('RGBA',(W,H),(0,0,0,0)); ds=ImageDraw.Draw(sh)
    ds.ellipse([cx-im.width*0.35,feet-7,cx+im.width*0.35,feet+5],fill=(0,0,0,110))
    global img
    img=Image.alpha_composite(img,sh)
    img.alpha_composite(im,(int(cx-im.width/2),int(feet-im.height)))
FL=set(sys.argv[3].split(',')) if len(sys.argv)>3 else set()
# (sprite, x, feet, enemy)
cast=[
 ('ojciec_walk_02.png',70,395,0),('anna_walk_01.png',150,425,0),('sebix_walk_02.png',60,465,0),
 ('chudy_walk_01.png',245,400,0),('maria_walk_02.png',190,470,0),('franco_walk_01.png',330,410,0),
 ('szajba_punch_02.png',440,445,0),('izzy_walk_01.png',300,488,0),
 ('pala_walk_01.png',600,420,1),('london_walk_01.png',645,470,1),('ethan_walk_01.png',720,405,1),
 ('szczur_walk_01.png',760,455,1),('zomo1_walk_01.png',850,410,1),('zomotarcza_walk_01.png',930,455,1),
 ('bolo_walk_01.png',880,480,1),
]
cast.sort(key=lambda c:c[2])
for n,x,f,e in cast:
    flip = (e==1) != (n.split('_')[0] in FL)
    place(spr(n,3 if n.startswith('izzy') else 2,flip),x,f)
# logo
lg=Image.open(P+'/logo_gry_uk.png').convert('RGBA')
lw=440; lg=lg.resize((lw,int(lg.height*lw/lg.width)),Image.LANCZOS)
img.alpha_composite(lg,(50,34))
# tagline
F=P+'/vcrfont.ttf'
def txt(s,x,y,size,col,anchor='la'):
    f=ImageFont.truetype(F,size); dd=ImageDraw.Draw(img)
    for dx,dy in [(-3,0),(3,0),(0,-3),(0,3),(-3,-3),(3,3),(-3,3),(3,-3),(4,5)]:
        dd.text((x+dx,y+dy),s,font=f,fill=(0,0,0,255),anchor=anchor)
    dd.text((x,y),s,font=f,fill=col,anchor=anchor)
txt("THEY TOOK YOUR PRIDE.",974,58,40,(255,255,255,255),'ra')
txt("TAKE IT BACK!",974,108,52,(235,25,35,255),'ra')
txt("ROGUELIKE DECK BUILDER",974,178,26,(255,214,40,255),'ra')
img.convert('RGB').save(OUT,quality=95)
