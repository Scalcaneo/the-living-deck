"""Draw the marsh plates and card grounds from scratch. Run at repository root."""
import math as m
import random as r
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageColor

OUT = Path("assets/marsh")
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(926)
U = r.uniform
C = r.choice
sin, cos, pi = m.sin, m.cos, m.pi


def start(width, height, scale):
    global W,H,S,X,Y
    W,H,S = width,height,scale
    Y,X = np.ogrid[:int(H*S),:int(W*S)]
    Y,X = Y.astype("f")/S, X.astype("f")/S


def layer(pixels=None):
    global im, pen
    if pixels is None:
        im = Image.new("RGBA",(int(W*S),int(H*S)))
    else:
        im = Image.fromarray(np.clip(pixels,0,255).astype(np.uint8)).convert("RGB")
    pen = ImageDraw.Draw(im,"RGBA")


def rgb(color,a=255):
    return (*ImageColor.getrgb("#"+color),int(a)) if isinstance(color,str) else color


def gradient(at, stops):
    return np.stack([np.interp(at,[s[0] for s in stops],[rgb(s[1])[i] for s in stops]) for i in range(3)],axis=-1).astype("f")


def grain(cell):
    a = rng.normal(size=(max(2,int(H/cell)),max(2,int(W/cell)))).astype("f")
    return np.asarray(Image.fromarray(a).resize((int(W*S),int(H*S)),Image.Resampling.BICUBIC))


def publish(name, grain_scale=1., shade=None):
    a = np.array(im)
    if shade is not None:
        a[:,:,:3] = (a[:,:,:3]*shade[:,:,None]).astype(np.uint8)
    noise = (grain(1/S)*4.7+grain(1.4)*2.3+grain(5)*1.8+grain(21)*1.2)*grain_scale
    a[:,:,:3] = np.clip(a[:,:,:3]+noise[:,:,None],0,255)
    Image.fromarray(a).save(OUT/(name+".webp"),quality=94,method=5)


def pt(x,y):
    return (round(x*S),round(y*S))


def line(path, col, w=1):
    pen.line([pt(*p) for p in path],rgb(col),max(1,round(w*S)),joint="curve")


def oval(x,y,rx,ry,col):
    pen.ellipse([pt(x-rx,y-ry),pt(x+rx,y+ry)],rgb(col))


def poly(path,col):
    pen.polygon([pt(*p) for p in path],rgb(col))


def leaf(x,y,ang,length,width,col,bend=0,vein=None):
    # Taper both ends. The center rib and edges follow a shared quadratic.
    c,d=cos(ang),sin(ang)
    def point(t,q):
        v=sin(t*pi)*bend + q*width*sin(t*pi)**.85*(1.2-.5*t)
        return x+c*length*t-d*v, y+d*length*t+c*v
    poly([point(k/14,1) for k in range(15)]+[point(k/14,-1) for k in range(13,0,-1)],col)
    if vein:
        line([point(k/14,-.13) for k in range(13)],vein,.58)
        if width>7:
            for j in range(3,11,2):
                line([point(j/14,0),point((j+2)/14,.91)],vein,.52)


def sprig(x,y,ang,h,bend,col,detail=None):
    def stem(t):
        return (x+h*t*cos(ang)-sin(ang)*bend*t*t,y+h*t*sin(ang)+cos(ang)*bend*t*t)
    line([stem(k/28) for k in range(29)],col,h/115)
    for j in range(4,12):
        t=j/12
        for sign in [-1,1]:
            lg=h*U(.135,.22)*(1.4-.75*t)
            leaf(*stem(t+(sign+1)*.012),ang+bend/h*t*1.7+sign*(1.26-t*.7),lg,lg*.115,col,lg*sign*.08,detail)
    leaf(*stem(.95),ang+bend/h*2,h*.14,h*.021,col)


def star(x,y,size,col):
    poly([(x+(size if i%2==0 else size*.25)*cos(pi*i/4),y+(size*1.43 if i%2==0 else size*.3)*sin(pi*i/4)) for i in range(8)],col)


def cattail(x,y,h,angle,c,col2):
    for side in [-1,1,1,-1]:
        leaf(x+U(-8,8),y,angle+side*U(.17,.66),U(.38,.9)*h,h*.025,c,-side*h*.06,col2)
    tx,ty=x+h*cos(angle),y+h*sin(angle)
    line([(x,y),(tx,ty)],c,h*.011)
    line([(tx,ty),(tx+h*.2*cos(angle),ty+h*.2*sin(angle))],c,h*.037)
    line([(tx,ty),(tx+h*.3*cos(angle),ty+h*.3*sin(angle))],c,h*.006)
    line([(tx-2,ty-3),(tx-2+h*.17*cos(angle),ty+h*.17*sin(angle))],col2,.8)


def willow(x,y,h,col):
    sign=1 if x<600 else -1
    def p(t,v):
        return x+sign*h*t,y+h*v
    poly([p(0,0),p(.1,-.36),p(.07,-.5),p(.19,-.72),p(.115,-.51),p(.16,-.35),p(.105,-.04),p(.14,0)],col)
    for k in range(8):
        a=U(-.14,.45)
        q=U(-.88,-.6)
        line([p(.115,-.41),p(a*.5,-.61),p(a,q)],col,h*.017)
        for j in range(20):
            t=U(-.14,.14)
            bx,by=p(a+t,q+t*t*3)
            oval(bx,by,h*.054,h*.048,col)
            leaf(bx,by,1.58,h*U(.1,.46),h*U(.002,.013),col,h*.022)
            line([(bx,by),(bx+h*.016,by+h*U(.15,.4))],col,.7)


def marsh(title):
    start(1280,720,1.5)
    x0,y0,rad=(861,204,132) if title else (607,213,87)
    d=np.hypot(X-x0,Y-y0)
    haze=grain(72)*9+grain(32)*4+grain(7)
    horizon=408
    sky=gradient(Y+haze,[(0,"06182e"),(110,"103352"),(245,"266079"),(356,"7aaba8"),(412,"ffc28a"),(461,"47828c"),(690,"0e2e40")])
    sky+=np.exp(-(d/268)**2)[:,:,None]*np.array([56,57,42])
    sky+=np.exp(-np.maximum(0,d-rad)[:,:,None]/42)*np.array([45,37,16])
    moon=gradient(Y+haze,[(y0-rad,"fffbd7"),(y0+rad,"ffd383")])
    sky=np.where((d<rad)[:,:,None],moon+grain(9)[:,:,None]*2,sky)
    layer(sky)
    for i in range(330):
        x,y=U(0,1280),U(0,348)
        if m.dist((x,y),(x0,y0))<rad+6:continue
        size=U(.4,1.5)
        if i%17==0:star(x,y,U(2,5),"f6db9b")
        else:oval(x,y,size,size,rgb("fff3ba",U(65,205)))
    for j in [rad+10,rad+14,rad+55]:
        pen.ellipse([pt(x0-j,y0-j),pt(x0+j,y0+j)],outline=rgb("ffe2a3",102 if j!=rad+55 else 50),width=1)
    for i in range(21):
        x=U(-50,W)
        y=U(160,370)
        for j in range(10):
            leaf(x+U(-130,130),y+U(-8,8),-.035,U(60,290),U(.25,3),rgb("f0e7bd",U(12,53)),U(-3,4))
    for i in range(11):
        x=U(x0-245,x0+260)
        y=y0+sin((x-x0)*.018)*32+U(-12,32)
        w=U(3,9)
        poly([(x-w,y-w*.6),(x-w*.42,y-w*.56),(x,y),(x+w*.5,y-w*.34),(x+w,y-w*.3),(x,y+w*.2)],"1a4054")
    for j,(h,base,col) in enumerate([(56,341,"658d91"),(43,359,"386b78"),(32,375,"235669"),(25,396,"173f53")]):
        profile=[]
        for x in range(-2,W+4,2):
            y=base+h*(.48*sin(x/109+j*2)+.24*sin(x/39-j)+.25*sin(x/22+2*j)+.09*sin(x/9))-max(0,abs(x-x0)-190)*.12
            profile.append((x,y+U(-1.8,1.8)))
            if r.random() < .65:
                s=U(.6,1.6)
                ht=U(7,19)*s
                poly([(x-s*4,y+4),(x,y-ht),(x+s*4,y+4)],col)
        poly(profile+[(W+2,412),(-2,412)],col)
    # Folded roofs of the canal settlement
    for x,y,w,h in [(760,379,35,63),(819,382,47,36),(864,386,67,37),(899,389,20,60),(485,393,48,44),(538,383,29,20)]:
        c="173e4b"
        y-=4
        poly([(x-w/2,y),(x-w/2,y-h),(x+w/2,y-h),(x+w/2,y)],c)
        poly([(x-w*.87,y-h+6),(x-w*.32,y-h-w*.12),(x,y-h-w*.64),(x+w*.32,y-h-w*.12),(x+w*.87,y-h+6)],c)
        line([(x,y-h-w*.5),(x,y-h-w*.89)],c,1.7)
        for k in range(3):
            oval(x+(k-1)*w*.26,y-h+11,1.2,3,rgb("ffe196",U(65,200)))
    # Water and broken metallic reflections
    water=gradient(Y+haze*.35,[(395,"4d9393"),(487,"1e586c"),(660,"07253a")])
    water+=np.exp(-((X-x0)/(45+(Y-396)*.66))**2)[:,:,None]*np.array([116,68,11])
    pen.bitmap((0,0),Image.fromarray(((Y+X*0>=405)*255).astype("uint8")),fill=(22,74,91))
    im.paste(Image.fromarray(np.clip(water[round(405*S):],0,255).astype(np.uint8)),(0,round(405*S)))
    for i in range(1700):
        x=U(0,W)
        y=405+U(0,1)**1.6*315
        f=(y-400)/320
        w=U(4,36)*(1+f)
        col=C(["0b354b","061f32","72bbb5"])
        if abs(x-x0)<U(18,50+f*215):
            col=C(["ffe799","ffba67","fff8ba"])
        leaf(x,y,0,w,U(.35,.8)+f,rgb(col,U(26,166)))
    for side,offset in [(1,0),(-1,W)]:
        for j,(length,y,col) in enumerate([(440,418,"10364a"),(352,460,"0c273d"),(235,519,"091f33")]):
            pts=[]
            for a in range(length):
                x=offset+side*a
                dy=sin(a/39)*4+sin(a/15)*2+(a-length)*.1
                pts.append((x,y+dy))
                if r.random()<.22:
                    leaf(x,y+dy+2,U(-2,-1.1),U(4,23),U(.6,3),col)
            poly(pts+[(offset+length*side-50,y+5),(offset,y+23)],col)
            for k in range(25):
                x=offset+side*U(0,length)
                line([(x,y+U(1,18)),(x+U(-40,40),y+U(1,14))],rgb(col,89))
            if j==1:
                willow(offset+side*110,y-20,340,col)
                willow(offset+side*234,y-10,189,col)
    for i in range(135):
        x,y=U(0,W),U(478,720)
        if abs(x-650)<340 and r.random()<.7:continue
        w=U(12,53)
        ang=U(0,pi*2)
        col=C(["082940","0f3844","134654"])
        poly([(x,y)]+[(x+cos(a/10+ang)*w,y+sin(a/10+ang)*w*.16) for a in range(59)],col)
        line([(x-w*.77,y-w*.1),(x-w*.42,y-w*.16),(x+w*.21,y-w*.16)],"407679",.85)
    # Overhanging boughs, drooping fronds and russet buds
    for sign,xx in [(1,0),(-1,W)]:
        for i in range(3):
            x,y=xx+U(-30,30),U(-40,50)
            length=U(200,439)
            path=[(x+sign*k*length/100,y+sin(k*.048)*30-k*.77) for k in range(101)]
            poly(path+[(x,-96)],"081f33")
            for k in range(0,95,2):
                a,b=path[k]
                n=U(28,173)*(1-k*.008)
                col=C(["0a263a","0b293b","102f41"])
                sprig(a,b,U(1.22,1.97),n,sign*U(-43,19),col)
                if k%10==0:
                    leaf(a,b,1.8,n*1.45,4,col,-14)
    shade=1-.53*(np.abs(X-658)/710)**3
    if title:
        shade=shade*(1-.72*np.exp(-(((X-260)/365)**4+((Y-349)/415)**4)))
    else:
        shade=shade*(1-.32*np.exp(-((Y-538)/95)**2))
    publish("dusk" if title else "arena",1.05,shade)


def foreground():
    start(1280,720,1.5)
    layer()
    for side,x0 in [(1,0),(-1,W)]:
        for i in range(15):
            x=x0+side*U(0,194)
            cattail(x,743,U(110,335)*(1-abs(x-x0)/385),U(-1.99,-1.1),"071e30","427078")
        for j in range(2):
            for i in range(47):
                x=x0+side*U(0,535)
                ht=270*(1-abs(x-x0)/641)**1.52*U(.45,1.44)
                col=C(["123e4b","0d3547","15515b"]) if not j else "061a2a"
                leaf(x,757,U(-2.7,-.39),ht,ht*U(.023,.078),col,U(-1,1)*ht*.19,"397370" if not j else "11384b")
            for i in range(7):
                x=x0+side*U(0,272)
                ht=U(99,312)*(1-abs(x-x0)/470)
                sprig(x,740,-1.57+side*U(-.38,1.39),ht,U(-43,44),C(["236164","0d3446","296665","245967"]) if not j else "061a2a")
        for i in range(3):
            sprig(x0+side*U(-10,211),734,-1.55+side*U(-.52,.94),U(113,221),side*U(-52,31),"427975","1c5360")
        for i in range(16):
            x=x0+side*U(0,319)
            y=U(566,753)+abs(x-x0)*.18
            line([(x+side*35,758),(x+side*18,y+35),(x,y)],"72917a",1)
            for k in range(5):
                leaf(x,y,-k*.68-.16,U(7,16),U(1.5,4.2),C(["f6b463","ed905a","ffd587","fece79","ba694e"]),2)
            oval(x,y,2.4,2.4,"ffe8ac")
        for i in range(6):
            sprig(x0+side*U(0,279),735,-1.55+side*U(-.44,1.04),U(48,154),U(-33,33),"081c2e")
    publish("bank",.73)


def fieldplate(idx):
    start(220,310,3)
    c1,c2,c3=[("6e9a88","d7da9a","395d4c"),("6889a1","dbc8ac","3e526b"),("d69563","f2d292","995541")][idx]
    layer(gradient(Y+grain(14)*1.65,[(0,c1),(180,c2),(245,"fff0c3")])+X[:,:,None]*0)
    oval(110,126,72,72,rgb("ffeab1",196))
    for k in range(58):
        a=k*pi/29
        line([(110+cos(a)*75,126+sin(a)*75),(110+cos(a)*U(79,108),126+sin(a)*U(79,108))],rgb("fff2bc",149),.5)
    for j in range(3):
        path=[(i,168+17*j+12*sin(i/29+j*4)+sin(i/7)+U(-2,2)) for i in range(221)]
        poly(path+[(220,280),(0,280)],rgb(c3,69+32*j))
    for sign,x0 in [(1,0),(-1,220)]:
        for i in range(7):
            x=x0+sign*U(6,50)
            a=-1.57+sign*U(-.5,.28)
            h=U(72,169)
            if idx==0:cattail(x,239,h,a,rgb(c3,162),c2)
            else:sprig(x,240,a,h,U(-30,24),rgb(c3,196))
        for i in range(12):
            x=x0+sign*U(7,91)
            leaf(x,248,U(-2.9,-.28),U(26,66),U(3,9),c3,8,c2)
        sprig(x0+sign*35,249,-1.55+sign*.35,83,22*sign,c2)
    for i in range(50):
        x,y=U(10,210),U(37,220)
        if i%6: oval(x,y,.9,.9,"fff5be")
        else: star(x,y,U(1.9,4.8),"fff5be")
    publish("ground%d"%idx,.95)


if __name__=="__main__":
    r.seed(3353)
    marsh(True)
    marsh(False)
    foreground()
    for i in range(3):fieldplate(i)
