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


# Separate the scene and card seeds so changes to a distant copse don't
# move a blossom on a companion's plate.
def seed(value):
    global rng
    r.seed(value)
    rng = np.random.default_rng(value)


def taper(a, b, c, width, col):
    """A tapered quadratic for branches, roof ridges and bird wings."""
    path = []
    for j in range(17):
        v = j/16
        u = 1-v
        path.append(tuple(u*u*x + 2*u*v*y + v*v*z for x,y,z in zip(a,b,c)))
    sides = [[],[]]
    for j, (x,y) in enumerate(path):
        x2,y2 = path[min(16,j+1)]
        angle = m.atan2(y2-y,x2-x)
        w = width*(1-j/16)
        sides[0].append((x-sin(angle)*w, y+cos(angle)*w))
        sides[1].append((x+sin(angle)*w, y-cos(angle)*w))
    poly(sides[0]+sides[1][::-1],col)


def night_sky(x0, y0, rad, haze):
    d=np.hypot(X-x0,Y-y0)
    # Amber light at water level, turquoise near the paper moon.
    sky=gradient(Y+haze,[(0,"041529"),(114,"102e4d"),(244,"28627a"),
                         (312,"76aaac"),(359,"efc183"),(405,"d88b65")])
    sky+=np.exp(-(d/244)**2)[:,:,None]*np.array([52,57,39])
    glow=np.maximum(0,d-rad)
    sky+=np.exp(-glow[:,:,None]/42)*np.array([49,43,15])
    sky+=np.exp(-glow[:,:,None]/9)*np.array([37,28,7])
    moon=gradient(Y+haze*.3,[(y0-rad,"fffce1"),(y0,"fff0b0"),(y0+rad,"ffce78")])
    moon+=np.maximum(0,grain(23)+.35*grain(6))[:,:,None]*np.array([-4,-8,-12])
    sky=np.where((d<rad)[:,:,None],moon,sky)
    layer(sky)
    for i in range(370):
        x,y=U(0,W),U(0,348)
        if m.dist((x,y),(x0,y0))<rad+6:continue
        size=U(.32,1.18)
        if i%21==0:star(x,y,U(2,4.6),"f6db9b")
        else:oval(x,y,size,size,rgb("fff3ba",U(55,178)))

    # Engraved halo with a compass mark at each quarter.
    for k,alpha in [(rad-2,122),(rad+13,95),(rad+17,70),(rad+45,53)]:
        box=[pt(x0-k,y0-k),pt(x0+k,y0+k)]
        pen.ellipse(box,outline=rgb("fff2b8",alpha),width=1)
    for i in range(72):
        a=i*pi/36
        p = lambda r: (x0+cos(a)*r,y0+sin(a)*r)
        inner=rad+13
        if i%18==0:
            star(*p(inner+2),4,rgb("fff0b1",191))
        else:
            line([p(inner),p(inner+(6 if i%3==0 else 2))],rgb("f6d798",94),.65)

    # The cloud contours turn towards the moon like a wet brush.
    for x,y,span in [(312,200,247),(290,257,229),(694,203,252),(670,265,310),
                     (380,295,275),(790,296,302),(630,340,194)]:
        for j in range(26):
            a=x+U(-.1,.55)*span
            dy=U(-6,8)
            leaf(a,y+dy,-.03,U(.11,.73)*span,U(.25,2.1),
                 rgb("f9edc7",U(8,36)),U(-2,1))
    # Two families flying in loose formation across the light.
    for x,y,w,f in [(-73,-11,6,-1),(-52,11,8,1),(-29,9,4,1),
                    (45,30,10,1),(65,22,7,-1),(86,12,6,1),(117,8,4,1),
                    (155,-3,4,-1),(-117,-11,3,-1),(-135,-22,5,1)]:
        a,b=x0+x,y0+y
        for side in [-1,1]:
            taper((a,b),(a+w*.33*side,b-w*.53*f),(a+w*side,b-w*.48),w*.13,"163c50")


def wooded_ridge(x0, depth, color, edge, roughness):
    # Jagged fir silhouettes with decreasing detail in the distance.
    j=depth
    profile=[]
    for x in range(-3,W+4,2):
        y=edge + roughness*(.45*sin(x/109+j*2)+.24*sin(x/39-j)+.28*sin(x/22+2*j)+.11*sin(x/9))
        y-=max(0,abs(x-x0)-190)*.14
        profile.append((x,y+U(-1.4,1.4)))
        if r.random() < .51:
            ht=U(4,16)*(.65+.22*j)*(1+.2*sin(x*.3))
            w=ht*U(.2,.32)
            crest=[(x,y-ht)]
            for d in [-1,1]:
                for p in [.43,.62,.86,1.14]:
                    crest.extend([(x+d*p*w,y+ht*(p-1)),(x+d*p*w*.32,y+ht*(p-1.14))])
                if d==-1:crest.reverse()
            poly(crest,color)
    poly(profile+[(W+2,410),(-2,410)],color)


def stilt_house(x,y,w,h,left_light,high=False):
    """Folded pagoda roof above a flood-proof open foundation."""
    side = 1 if left_light else -1
    def p(u,v):
        return x+side*u*w, y+v*w
    body="133a4c"
    shade="0e2e41"
    glow="507780"
    # The floodline is at 405, so even the tallest towers need pilings.
    for i in [-.41,-.13,.06,.33]:
        a,b=p(i,h)
        line([(a,404),(a,b)],shade,w*.09)
    for a in [-.37,.05]:
        line([p(a,h),p(a+.26,h+.26)],body,1.35)
        line([p(a+.26,h),p(a,h+.26)],body,1.35)
    poly([p(-.49,-.03),p(.49,-.03),p(.49,h),p(-.49,h)],body)
    poly([p(-.49,-.05),p(-.19,.03),p(-.19,h),p(-.49,h-.015)],"286072")
    poly([p(-.19,.04),p(.49,-.03),p(.49,.11),p(-.19,.16)],shade)
    # Engraved horizontal siding is quieter than the lit window slits.
    for j in range(3,int(h*14)):
        v=j/14
        line([p(-.48,v),p(-.21,v+.01)],rgb(glow,115),.45)
        line([p(-.18,v+.01),p(.47,v)],rgb(glow,47),.45)
    for v in [h-.07,h]:
        line([p(-.58,v),p(-.15,v+.024),p(.58,v)],shade,1.65)
        line([p(-.58,v),p(-.15,v+.024)],glow,.65)
    for u in [-.48,-.2,.48]:
        line([p(u,.02),p(u,h)],shade,1.2)
    for row in range(max(1,int((h-.1)/.37))):
        for i,u in enumerate([-.35,-.07,.1,.27,.39]):
            v=.22+row*.37
            bright=(i==0 or (i!=4 and U(0,1)<.55)) and v<h-.14
            if v>h-.13: continue
            a,b=p(u,v)
            if bright:
                oval(a,b,w*.116,w*.15,rgb("f8d990",15))
            line([p(u,v-.038),p(u,v+.085)],"ffc881" if bright else "0b293e",w*.057)
            line([p(u-.048,v+.013),p(u+.052,v+.013)],shade,.55)
    # A steep roof with a turned lip and light catching only its near verge.
    top=-.86 if high else -.66
    poly([p(-.8,-.03),p(-.44,-.195),p(-.22,-.4),p(.01,top),
          p(.28,-.32),p(.47,-.18),p(.79,-.05),p(-.19,.086)],shade)
    poly([p(-.8,-.03),p(-.44,-.195),p(-.22,-.4),p(.01,top),p(-.19,.086)],"2c596a")
    for u in [-.66,-.47,-.28,.01,.24,.5,.67]:
        line([p(.01,top),p(u*.65,-.21),p(u,.059-abs(u+.15)*.096)],rgb(glow,138),.64)
    line([p(-.81,-.054),p(-.19,.064),p(.78,-.058)],"759694",.86)
    line([p(-.81,-.07),p(-.45,-.205),p(-.21,-.42),p(.01,top)],"b0b490",.7)
    if high:
        # Tall stacks double as a lantern for the boatmen.
        poly([p(-.12,top+.14),p(-.12,top-.13),p(.11,top-.13),p(.11,top+.14)],shade)
        line([p(-.04,top-.1),p(-.04,top+.06)],"fad286",w*.064)
        poly([p(-.25,top-.12),p(0,top-.39),p(.25,top-.12)],body)
        top-=.37
    line([p(.01,top+.05),p(.01,top-.26)],"16344a",1.15)
    oval(*p(.01,top-.195),1.2,1.2,"ccab73")


def district():
    # The aqueduct links the cisterns on opposite banks. Negative spaces
    # under each arch let the more distant hills show through.
    for a,b,y in [(349,485,387),(470,561,379),(714,903,382),(875,1000,374)]:
        span=(b-a)/7
        for k in range(7):
            x=a+span*k
            path=[(x+span*i/18, y+17-sin(pi*i/18)**.54*12) for i in range(19)]
            poly([(x,y),(x,y+20)]+path+[(x+span,y+20),(x+span,y)],"183e50")
            line([(x,y+7),(x,405)],"163c4a",3)
            line([(x,y-6),(x,y)],"183e50",1.3)
        line([(a,y-4),(b,y-4)],"235666",1.2)
        line([(a,y),(b,y)],"456f76",1.1)
    stilt_house(448,364,33,.56,False)
    stilt_house(486,345,45,.96,False)
    stilt_house(532,359,27,.86,False)
    stilt_house(827,343,54,.75,True)
    stilt_house(893,340,36,1.27,True)
    stilt_house(866,356,46,.74,True)
    stilt_house(773,322,41,1.47,True,True)
    stilt_house(739,357,31,.92,True)
    for x in [441,538,720,775,817,925]:
        line([(x,405),(x,379)],"153441",1.6)
        line([(x,380),(x+8,380)],"153441",1.3)
        oval(x+7,386,2,3,rgb("e9b666",186))
        oval(x+7,386,5,6,rgb("e9b666",24))


def willow(x,y,h):
    """A scarred leaning trunk, with strands hanging in uneven curtains."""
    sign=1 if x<600 else -1
    bark="092637"
    def p(t,v):
        return x+sign*h*t,y+h*v
    # A visibly twisted fork, including the broken knee in the trunk and
    # exposed roots on its outside bank.
    poly([p(-.145,0),p(-.039,-.107),p(.017,-.33),p(.052,-.416),
          p(.033,-.61),p(.095,-.559),p(.122,-.415),p(.085,-.32),
          p(.058,-.15),p(.079,-.074),p(.24,0)],bark)
    for j in range(12):
        a=U(-.08,.04)
        taper(p(a*.32+.04,-.23),p(a,-.06),p(a*5,0),U(.005,.04)*h,bark)
    for i in range(11):
        u=U(.058,.089)
        taper(p(u,-.4),p(u-.08,-.2),p(u-.052,-.032),h*U(.002,.006),
              rgb("376477",U(36,112)))
    taper(p(.123,-.437),p(.068,-.328),p(.056,-.175),.006*h,"2e5b67")
    taper(p(.085,-.47),p(.025,-.38),p(.028,-.27),.007*h,"1f4653")
    # Branch endpoints vary in height to keep windows of open sky.
    points=[]
    for j,(a,b) in enumerate([(-.22,-.69),(-.125,-.84),(.037,-.93),(.23,-.86),
                              (.37,-.76),(.48,-.71),(.25,-.59),(-.21,-.52)]):
        a+=U(-.04,.04)
        b+=U(-.055,.055)
        root=p(.069,-.39-U(.0,.07))
        q=p(a*.85,b+.24)
        tip=p(a,b)
        taper(root,q,tip,.032*h,bark)
        taper(p(.09,-.43),q,tip,.006*h,rgb("497378",72))
        for side in [-1,1]:
            taper(p(.075,-.45),p(a*.86,b+.12),p(a+.13*side,b+.066),h*.014,bark)
        points.append((a,b))
    for a,b in points:
        for j in range(24):
            u=U(-.137,.137)
            top=b+u*u*4+U(-.035,.034)
            tx,ty=p(a+u,top)
            length=U(.18,.47)
            end=min(-.087,top+length)
            q=p(a+u+U(-.06,.035),top+length*.56)
            taper((tx,ty),q,p(a+u-.017,end),U(.003,.017)*h,"103344")
            for k in range(8):
                v=k*.118
                side=1 if k%2 else -1
                bx=tx+sin(pi*v)*(q[0]-tx)*.45
                by=ty+(end-top)*v*h
                leaf(bx,by,1.62+.26*side,U(.026,.10)*h,.006*h,
                     C(["0b293b","113348","13374a"]),side*.004*h)
            if j%4==0:
                taper((tx,ty),q,p(a+u-.021,end+.012),.003*h,rgb("5a8782",75))
    # Crowns use short slash marks to break up their outlines.
    for a,b in points:
        for j in range(38):
            u=U(-.148,.153)
            top=b+u*u*4+U(-.047,.018)
            tx,ty=p(a+u,top)
            leaf(tx,ty,1.55+U(-.31,.31),U(.088,.23)*h,U(.009,.034)*h,bark,h*.012)
            for k in range(7):
                x1,y1=tx+U(-.02,.02)*h,ty+U(-.025,.045)*h
                leaf(x1,y1,U(.6,2.41),h*U(.018,.077),h*.005,
                     C(["0f3042","133747","103344","092537"]),.005*h)
        for j in range(25):
            u=U(-.05,.145)
            tx,ty=p(a+u,b+u*u*3.7+U(-.05,-.02))
            leaf(tx,ty,U(1.11,2.13),U(.012,.06)*h,.003*h,rgb("568d86",79),.004*h)


        # Trailing young shoots bridge the darker masses of hanging moss.
        for i in [2,5,6]:
            tx,ty=p(a+.127,b+.042)
            ex,ey=p(a+.147+.03*sin(i),min(-.08,b+.25+i*.042))
            for j in range(21):
                t=j/21
                point=(tx+(ex-tx)*t+sin(t*6)*4,ty+(ey-ty)*t)
                leaf(*point,1.49+(-1)**j*.37,h*(.04-.016*t),
                     h*.003,rgb("244e5b",146),h*.004)


def canal(x0,horizon):
    # Reflect the painted banks in several bands of increasingly long waves.
    start_y=round(horizon*S)
    source=np.asarray(im)
    z=Y[start_y:]-horizon
    patches=grain(16)[start_y:]
    phase=rng.uniform(0,pi*2,(len(z),1))
    swell=np.sin(z*.21+X*.026+patches*.21)
    fine=np.sin(z*3.4+X*.07+phase)
    crests=patches*.3+swell*.18+fine*.5+sin(.6)*np.cos(z*.80+X*.013)
    horizontal=np.rint(S*(X+crests*(2+z*.12))).astype(np.int32).clip(0,len(X[0])-1)
    vertical=np.rint(S*(horizon-z*1.44+crests*(3+z*.164))).astype(np.int32).clip(0,start_y-1)
    reflected=source[vertical,horizontal,:3]
    water=gradient(z+patches*2,[(0,"568f8f"),(47,"276879"),(130,"154456"),(290,"0b273d")])
    mix=np.exp(-z/83)[:,:,None]*.7
    water=water*(1-mix)+reflected*mix
    arc=(X-x0+crests*z*.13)/(41+z*.64)
    water+=np.exp(-arc*arc)[:,:,None]*np.array([93,56,16])
    water+=crests[:,:,None]*np.array([5,6,7])
    im.paste(Image.fromarray(np.clip(water,0,255).astype(np.uint8)),(0,start_y))
    for i in range(2110):
        x=U(0,W)
        y=horizon+U(0,1)**1.43*(H-horizon)
        f=(y-horizon)/(H-horizon)
        width=U(4,23)*(1+f*2)
        color=C(["0b354b","061f32","72bbb5","267282"])
        if abs(x-x0)<U(13,61+f*187):
            color=C(["ffd991","ffbf73","ffedb1"])
        leaf(x,y,U(-.032,.032),width,U(.27,.66)+f*.67,rgb(color,U(23,132)),U(-.8,.8))
    # The boat lamps cast far less light than the moon.
    for x in [441,538,720,775,817,925]:
        for j in range(20):
            a,b=x+U(1,8)+sin(j),horizon+j*U(1.4,2.7)
            leaf(a,b,0,U(1,j*.6+5),U(.15,.71),rgb("dfa672",U(39,129)))


def mudflat(side,length,y,col):
    x0=0 if side==1 else W
    def edge(d):
        return x0+side*d,y+sin(d/39)*4+sin(d/15)*2+(d-length)*.11
    path=[edge(d) for d in range(length+1)]
    for d in range(length):
        x,b=edge(d)
        if U(0,1)<.22:
            leaf(x,b+2,U(-2,-1.1),U(3,20),U(.44,2.45),col)
        if d%35==0:
            oval(x,b+1,U(6,20),U(3,6),col)
    # On the water side, add narrow ledges stepping down to the waterline.
    for i in range(20):
        a,b=edge(U(0,length))
        line([(a,b+3),(a+U(-22,22),b+U(9,24))],rgb(col,85))
    poly(path+[(x0+side*(length-23),y+4),(x0+side*(length-124),y+11),(x0,y+18)],col)
    for k in range(39):
        a=x0+side*U(0,length)
        b=y+U(3,23)
        leaf(a,b,0,U(8,45),U(.32,1.1),rgb(col,103))
    for k in range(9):
        x,b=edge(U(10,length))
        for j in range(8):
            leaf(x,b,U(-2.4,-.68),U(8,29),U(.5,2.05),C([col,"113443"]),U(-2,2))


def marsh(title):
    seed(3353 if title else 926)
    start(1280,720,1.5)
    x0,y0,rad=(861,204,132) if title else (607,213,87)
    horizon=405
    haze=grain(72)*9+grain(32)*4+grain(7)
    night_sky(x0,y0,rad,haze)
    for j,(height,base,col) in enumerate([(62,349,"759e99"),(39,363,"487a80"),
                                          (32,387,"286076"),(16,402,"163e53")]):
        wooded_ridge(x0,j,col,base,height)
        if j<3:
            for i in range(68):
                x=U(0,W)
                y=base+U(7,18)
                leaf(x,y,-.015,U(66,238),U(.3,4.5),rgb("dbe4be",U(9,33)),U(-5,4))
    district()
    for side,offset in [(1,0),(-1,W)]:
        willow(offset+side*97,433,307 if side==1 else 343)
        willow(offset+side*215,437,192 if side==1 else 177)
    canal(x0,horizon)
    for side in [-1,1]:
        for l,y,col in [(414,413,"14394b"),(330,445,"0a283c"),(214,494,"092136")]:
            mudflat(side,l,y,col)
    for i in range(123):
        x,y=U(0,W),U(475,720)
        if abs(x-650)<365 and y<603: continue
        if abs(x-650)<356 and r.random()<.8:continue
        w=U(9,43)
        ang=U(0,pi*2)
        col=C(["082940","0f3844","134654"])
        poly([(x,y)]+[(x+cos(a/10+ang)*w,y+sin(a/10+ang)*w*.16) for a in range(59)],col)
        line([(x-w*.77,y-w*.1),(x-w*.42,y-w*.16),(x+w*.21,y-w*.16)],"407679",.85)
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
    publish("dusk" if title else "arena",1.0,shade)


def foreground():
    seed(572)
    start(1280,720,1.5)
    layer()
    for side,x0 in [(1,0),(-1,W)]:
        for i in range(15):
            x=x0+side*U(0,194)
            h=U(110,335)*(1-abs(x-x0)/385)
            angle=U(-1.99,-1.1)
            # Keep tall stems outside the swinging corner of Knell's label.
            if side<0 and x+cos(angle)*h*1.3<1168:
                angle=-1.52
            cattail(x,743,h,angle,"071e30","427078")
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
    margin()
    publish("bank",.73)


def blossom(x,y,size):
    """Nested sepals and petal veins of the marsh lily."""
    for count,scale,palette in [
        (7,1.10,["994859","b45459"]),
        (6,.94,["e37c54","f68757"]),
        (5,.76,["fbae60","ffc16d"]),
        (3,.48,["ffe298","ffe9b8"]),
    ]:
        for i in range(count):
            f=i/(count-1)-.5
            angle=-pi/2+f*(1.85*scale+.9)
            length=size*(scale-.1*f*f)
            leaf(x,y,angle,length,length*.214,palette[i%2],
                 length*.22*f,"e58455" if count==5 else None)
    oval(x,y,size*.27,size*.09,"ffc969")
    leaf(x,y+.03*size,-.29,size*.85,size*.11,"7e9757",size*.09)


def margin():
    # Broad folded leaves behind each flower provide a dark ground. Keep
    # the nearest bloom well below the tilted names on the rightmost card.
    for sign,x in [(1,0),(-1,W)]:
        for i in range(4):
            a=x+sign*(8+i*40)
            b=[622,716,650,705][i]
            for side in [-1,1]:
                angle=-pi/2+side*U(.77,1.4)
                leaf(a,b+8,angle,U(58,132),U(9,22),
                     C(["0b373f","194b4b","15585c"]),side*U(9,19),"37827a")
            leaf(a,b+5,-.19,57,11,"072839",7,"23565b")
        blooms=[]
        for i in range(3):
            a=x+sign*(35+i*48)
            b=[622,699,666][i] + (8 if sign<0 else 0)
            size=[36,28,19][i]
            line([(a,b),(a+sign*9,b+56),(a,741)],"598468",2)
            blooms.append((a,b,size))
        # Tiny seed plumes, lit on the outside like the cut edge of a page.
        for i in range(4):
            a=x+sign*U(12,115)
            b=U(467,607)
            length=U(89,119)
            polyline=[(a,b+length),(a+sign*9,b+48),(a,b)]
            line(polyline,"588b75",1.2)
            for j in range(17):
                angle=-pi/2+(-1)**j*U(.25,.78)
                leaf(a+sign*j*.46,b+j*3,angle,U(7,14),1.3,
                     C(["60917a","92ad79","85a488"]),.74)
        for bloom in blooms:
            blossom(*bloom)


def halo(index):
    y=[126,114,119][index]
    oval(110,y,72,72,rgb("ffecac",194))
    for radius in [69,76]:
        pen.ellipse([pt(110-radius,y-radius),pt(110+radius,y+radius)],
                    outline=rgb("fff8c4",161),width=2)
    for k in range(48):
        a=k*pi/24
        def polar(rad):
            return (110+cos(a)*rad,y+sin(a)*rad)
        if k%4==0:
            star(*polar(86),2.7,rgb("fff2bc",226))
            continue
        line([polar(76),polar(93 if k%2==0 else 82)],rgb("fff2bc",169),.65)
        if k%2==0:
            oval(*polar(96),.7,.7,"fff1b3")


def silk():
    white=rgb("f6efda",180)
    for sign,x in [(1,0),(-1,220)]:
        for i in range(4):
            y=22+i*16
            line([(x+sign*t*3,y-1.8*t+sin(t*pi/31)*31) for t in range(32)],white,.6)
        for i in range(3):
            a=x+sign*(19+15*i)
            y=51+11*(i%2)
            line([(a,19),(a,y)],white,.65)
            # Empty shells, hollow at the bottom, from Purl's old rafters.
            oval(a,y+9,4,10,rgb("e4dfbf",191))
            for j in range(5):
                line([(a-3,y+j*3+3),(a+3,y+j*3+6)],"fff5ce",.5)
            oval(a,y+17,2.2,1.2,"685983")


def ceramic():
    # Knell's squared key appears stamped into one of the ceramic tiles.
    glaze=rgb("fff1c3",173)
    for x in [31,189]:
        line([(x,16),(x,42)],glaze,1.1)
        pen.ellipse([pt(x-9,42),pt(x+9,60)],outline=glaze,width=4)
        line([(x,60),(x,86)],glaze,1.8)
        for y in [78,84]:
            line([(x,y),(x+7,y)],glaze,2)
    for k in range(7):
        y=134+k*14
        for j in range(7):
            x=j*40-(k%2)*20
            for rad in [10,14,20]:
                pen.arc([pt(x-rad,y-rad),pt(x+rad,y+rad)],180,360,
                        fill=rgb("f9d894",141),width=2)


def fieldplate(idx):
    seed(458+idx)
    start(220,310,3)
    palette=[("477f76","dbd999","2e594f"),
             ("3f5677","e8cda9","384a67"),
             ("be6553","f8d087","894442")]
    c1,c2,c3=palette[idx]
    layer(gradient(Y+grain(14)*1.65,[(0,c1),(180,c2),(245,"fff0c3")])+X[:,:,None]*0)
    halo(idx)
    for j in range(3):
        path=[(i,168+17*j+12*sin(i/29+j*4)+sin(i/7)+U(-2,2)) for i in range(221)]
        poly(path+[(220,280),(0,280)],rgb(c3,69+32*j))
    if idx==1:silk()
    if idx==2:ceramic()
    for sign,x0 in [(1,0),(-1,220)]:
        for i in range(6):
            x=x0+sign*U(6,48)
            a=-1.57+sign*U(-.24,.18)
            h=U(75,149)
            if idx==0:
                cattail(x,239,h,a,rgb(c3,185),c2)
            elif idx==1:
                sprig(x,240,a,h,U(-20,24),rgb(c3,204))
            else:
                # Fans of sea grass growing between submerged tiles.
                for j in range(4):
                    leaf(x,243,-1.97+j*.25,U(64,130),U(3,9),rgb(c3,151),U(-9,9),c2)
        for i in range(12):
            x=x0+sign*U(7,91)
            leaf(x,248,U(-2.9,-.28),U(26,66),U(3,9),c3,8,c2)
        sprig(x0+sign*35,249,-1.55+sign*.35,83,22*sign,c2)
    for i in range(40):
        x,y=U(10,210),U(37,220)
        if i%6: oval(x,y,.9,.9,"fff5be")
        else: star(x,y,U(1.9,4.8),"fff5be")
    publish("ground%d"%idx,.95)


if __name__=="__main__":
    marsh(True)
    marsh(False)
    foreground()
    for i in range(3):fieldplate(i)
