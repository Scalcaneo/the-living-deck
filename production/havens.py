"""Five migration plates. Run python3 production/havens.py [brine flint loom prism tempest]."""
import sys
from math import atan2, dist

import numpy as np

import landscape as ink
from landscape import C, U, cos, gradient, grain, leaf, line, oval, pi, poly, rgb, sin, sprig, star, taper

TAU = 2*pi


def wash(stops, x, y, width, height, color):
    haze = grain(41)*10 + grain(10)*2
    backdrop = gradient(ink.Y+haze, stops)
    glow = np.exp(-((ink.X-x)/width)**2-((ink.Y-y)/height)**2)
    ink.layer(backdrop + glow[:, :, None]*color)


def halo(x, y, size, color):
    for i in range(24, 0, -1):
        r = size*i/24
        oval(x, y, r, r, rgb(color, (1-i/25)**2*19))


def dust(x, y, width, height, count, tint, ratio=1):
    for i in range(count):
        px, py = U(x, x+width), U(y, y+height)
        r = U(.35, 1.15)*ratio
        color = rgb(tint, U(60, 174))
        if i%15:
            oval(px, py, r, r, color)
        else:
            star(px, py, r*2, color)


def mist(y, w, tint, layers=85):
    for i in range(layers):
        leaf(U(-160, 1150), y+U(-w, w), U(-.02, .02), U(80, 390), U(1, 11),
             rgb(tint, U(4, 28)), U(-11, 13))


def settle(name):
    """Restrain the ink behind the cards and bars, then glaze the lower third."""
    x, y = ink.X, ink.Y
    labels = np.clip((161-y)/115, 0, 1)*.76
    labels = labels + np.clip((222-y)/84, 0, 1)*np.clip((np.abs(x-625)-266)/195, 0, 1)*.38
    lane = np.clip((y-336)/121, 0, 1)*.34+np.clip((y-453)/182, 0, 1)*.18
    boss = .32*np.exp(-((x-1120)/205)**4-((y-384)/161)**4)
    k = np.clip(labels+lane+boss, 0, .83)[:, :, None]
    veil = gradient(y, [(60,"0b1c32"),(385,"15233a"),(619,"0b2536")])
    ink.layer(np.asarray(ink.im)*(1-k)+veil*k)
    ink.publish(name, .93, np.clip(1-.29*((x-590)/644)**4, .72, 1))


def coral(x, y, angle, size, width, depth, paint):
    """Forking stag coral. The mouths retain a little gold from the sun."""
    bend = U(-.5, .5)
    def at(t):
        a = angle+bend*t
        return x+size*t*cos(a), y+size*t*sin(a)
    path = [at(i/8) for i in range(9)]
    line(path, paint[0], width*1.4)
    line(path, paint[1], width*.96)
    line([(a-width*.24, b-width*.12) for a, b in path[:7]], paint[2], width*.15)
    if depth:
        for sign in [-1, 1]:
            coral(*at(U(.67, 1)), angle*.8-.32+bend+sign*U(.25,.75),
                  size*U(.5,.84), width*.7, depth-1, paint)
    else:
        oval(*at(1), width*.52, width*.53, paint[2])


def jelly(x, y, size):
    def p(a, b):
        return x+size*(a+.18*b), y+size*(b-.18*a)
    for i in range(10):
        r = U(-.75,.75)
        length = U(1.3, 3.4)
        path = [p(r*(1-t*.44)+.085*sin(9*t+i)*t, length*t+.12) for t in np.linspace(0, 1, 42)]
        line(path, rgb("9ef8d2", U(75,175)), U(.013,.046)*size)
    halo(x, y, size*1.86, "32c6bc")
    hood = [p(cos(a), -.78*sin(a)) for a in np.linspace(0, pi, 41)]
    edge = [p(-cos(a), .195*sin(a)+.036*sin(19*a)) for a in np.linspace(0, pi, 72)]
    poly(hood+edge, rgb("80febc", 91))
    line(hood, "96ebb9", .05*size)
    line(edge, "fbcb87", .035*size)
    for i in range(8):
        a = pi*i/7
        taper(p(0,-.77), p(cos(a)*.62,-.63), p(cos(a), .2*sin(a)),
              size*.023, rgb("ffe395", 139))
    oval(*p(-.32,-.49), size*.159, size*.067, "d6ffb2")


def reef_ruin(x, y, size, shift, near):
    # Chipped blocks from an old arch stand among the sea fans.
    shadow, face, cap = ("122e47","195066","488585") if near else (
        "226477","29798a","4d9a9d")
    def p(a, b):
        return x+size*(a+shift*b), y+size*(b-shift*a)
    for n in range(10):
        v = .6*n
        w = U(.44, .5) if n else .65
        uv = U(-.37,.16)
        poly([p(-w,v),p(w,v),p(w,v+.61),p(-w,v+.61)], shadow)
        poly([p(uv,v),p(w,v),p(w,v+.43),p(w-.13,v+.54),p(uv,v+.58)],face)
        line([p(uv,v),p(w,v)], cap, 1.6)
        for i in range(10):
            t = U(-w,w)
            line([p(t,v+.05),p(t,v+U(.09,.45))],rgb(cap,U(21,95)),.9)
        if n%3 == 0:
            for v0 in [.09,.46]:
                line([p(-w-.05,v+v0),p(w+.05,v+v0)], cap, size*.036)
            for k in range(3):
                u = (k-1)*.27
                line([p(u-.116,v+.29), p(u,v+.14), p(u+.116,v+.29),
                      p(u,v+.41), p(u-.116,v+.29)], cap, size*.021)
    for i in range(14):
        leaf(*p(U(-.49,.56),.04), U(-2.33,-.81), U(.12,.78)*size,
             .053*size, C([shadow,face]), U(-.1,.2)*size, cap)


def brine():
    wash([(0,"132d4b"),(135,"1b7882"),(223,"22adad"),(374,"205c78"),
          (520,"16344b"),(700,"09213b")], 522, 112, 264, 136, [104,78,52])
    # Soft caustics and tilted rays under the surface.
    for i in range(105):
        u = U(201, 922)
        v = U(80,142)
        w = U(7,51)
        poly([(u,v),(u+w,v),(u-53+w*2.6,605),(u-166-w,605)],
             rgb("d3ffbb", U(1,8)))
    for i in range(150):
        x = U(226,870)
        y = U(70,165)
        leaf(x, y, U(-.05,.05), U(7,86), U(.4,4.2), rgb("eaffbd",U(9,84)), U(-5,5))
    dust(0,127,1200,345,380,"e0ffdf")
    for i in range(86):
        x = U(410,819)
        y = 262+36*sin(.012*x)+U(-26,27)
        w = U(4.9,14.6)
        c = rgb("16526a",U(80,169))
        leaf(x,y,U(-.28,.08),w,w*.19,c)
        poly([(x+w*.84,y-1),(x+1.23*w,y-w*.28),(x+1.14*w,y+w*.16)],c)
    for x in range(-11,1280,33):
        y = U(350,396)-abs(x-550)*.185
        taper((x,548),(x+U(-32,35),y),(x+U(-29,11),y),U(51,89),"226477")
    for x, y, size, shift in [(348,285,32,.17),(411,314,44,-.1),(692,367,23,.08),(734,318,28,-.16),
                              (813,305,32,-.24)]:
        reef_ruin(x, y, size, shift, False)
    fade = np.clip((ink.Y-386)/122,0,1)[:, :, None]
    tint = gradient(ink.Y+grain(36)*8,[(422,"1b6378"),(620,"0a2d48")])
    ink.layer(np.asarray(ink.im)*(1-fade)+tint*fade)
    mist(455,64,"51c3c4")
    for x, y, size, shift in [(218,292,74,-.17),(308,372,55,-.04),(856,271,61,.22),(950,251,69,-.16)]:
        reef_ruin(x, y, size, shift, True)
    for side, x0 in [(1,0),(-1,1280)]:
        for j in range(25):
            x = x0+side*U(0,475)
            y = 249+abs(x-x0)*.77
            taper((x,718),(x+U(-80,80),y),(x,y+U(-80,80)),U(73,192),
                  C(["0c2941","134251","123048"]))
        for j in range(59):
            x = x0+side*U(0,295)
            h = (355-abs(x-x0))*U(.32,1.4)
            a = U(-2.17,-1.02)
            leaf(x,650,a,h,h*.079,C(["103049","14515f","0c2139"]),side*U(-8,55),"286976")
    # A curtain of ribbon kelp curls in from the foreground.
    for edge, d in [(0,1),(1280,-1)]:
        for k in range(28):
            x = edge+d*U(-40,119)
            h = U(161,461)
            a = U(.1,.66)*d
            stem = [(x+h*(a*q*q+.052*sin(q*8)), y) for q,y in
                    ((j/30, -9+h*j/30) for j in range(31))]
            c = C(["08253e","0e3d50","102b44"])
            line(stem, c, h*.009)
            for j in range(8,30,2):
                leaf(*stem[j],-1.16*a+1.6+(-1)**(j//2)*.68,h*.23,h*.018,c,-11,"205164")
    jelly(391,223,33)
    jelly(327,182,14)
    jelly(787,195,22)
    jelly(859,219,11)
    for x, y, w in [(157,453,71),(1075,419,71),(91,488,88),(146,531,56),(240,620,48),(1147,513,86),
                    (987,568,29),(1183,612,77),(78,621,74)]:
        coral(x, y, U(-2,-1), w, w*.21, 4, C([("5e3352","b75163","e8876e"),
                                               ("204655","187874","87c494")]))
    coral(186,589,-1.18,91,17,5,("6e3253","d35361","ffa767"))
    coral(1181,583,-1.71,88,13,5,("6e3253","d35361","ffa767"))
    for x in [-5,83,171,942,1084,1229]:
        for j in range(41):
            xx = x+U(-96,106)
            h = U(12,144)
            leaf(xx,643,U(-2.31,-.96),h,h*.078,C(["081b35","102d44"]),
                 U(-14,22),"255263")
    for j in range(28):
        x = C([177,364,930])+U(-55,61)
        y = U(174,451)
        r = U(1.1,5)
        oval(x,y,r,r,rgb("c6ffd4",69))
        oval(x-.28*r,y-.38*r,r*.34,r*.26,rgb("fffed4",154))


def basalt(x, y, w, near):
    edge, shadow, face, lit = ("b66246","11192d","29243b","512d40") if near else (
        "ed8750","322039","57293d","954139")
    mirror = 1 if x < 555 else -1
    def p(u,v):
        return x+w*u*mirror,y+v*w
    top = [p(-.5,-.025),p(-.11,-.162),p(.5,-.062),p(.33,.14),p(-.25,.177)]
    poly(top+[p(-.49,8),p(.5,8),p(.5,0)],shadow)
    poly([top[4],top[3],p(.27,8),p(-.25,8)],face)
    poly([top[3],top[2],p(.52,8),p(.25,8)],lit)
    poly(top,lit)
    line(top[1:]+[top[0]],edge,1.3)
    for i in range(23):
        u = U(-.31,.48)
        v = U(.2,1.9)
        line([p(u,v),p(u+U(-.02,.02),v+U(.05,.64))],rgb(shadow,U(48,155)),U(.6,1.8))
    for i in range(4):
        v = U(.32,1.7)
        line([p(-.25,v),p(.31,v+U(-.12,.07)),p(.47,v-.18)], shadow, 1.6)
    if not near and U(0,1)>.63:
        x1, y1 = p(.39,.04)
        for h in range(10):
            dx = U(-3,3)
            line([(x1+dx,y1),(x1+dx+U(-3,3),y1+U(40,250))],
                 C(["fa5827","e53c22","d94021","ff9638"]),U(1,3))
        halo(x1,y1,w*.79,"ff732c")


def flint():
    wash([(40,"1f1e35"),(162,"802242"),(267,"e95226"),(342,"ff9847"),
          (490,"992f31"),(665,"312137")],573,286,201,91,[38,96,54])
    # Lean clouds of ash against the light to give the eruption a direction.
    for i in range(22):
        a = i/21
        x,y = 542+318*a*a+U(-48,58)*a,267-239*a
        size = 20+85*a
        for j in range(10):
            oval(x+U(-1,1)*size,y+U(-.38,.38)*size,size*U(.19,.8),size*.39,
                 rgb(C(["412339","591d3c","7d2738"]),U(24,100)))
    mist(194,49,"ff902b")
    for i in range(130):
        x = 541+U(-133,138)
        y = U(125,238)
        leaf(x,y,-atan2(264-y,x-541),U(1,13),.81,rgb("ffd755",U(71,233)))
    for i in range(16):
        taper((534,274),(U(455,625),U(128,224)),(U(406,688),315),
              U(.4,2.6),rgb("ffb52b",142))
    poly([(180,401),(396,333),(482,275),(512,259),(563,258),(664,315),
          (807,372),(971,407)],"4f223b")
    for i in range(42):
        x = U(230,857)
        path = [(U(501,569),260)]
        for j in range(1,9):
            a = j/8
            path.append((536+(x-536)*a**1.32+U(-11,11),258+132*a))
        line(path,C(["6e2d3a","942f30","762731","60213a"]),U(2,13))
        if i%4==0:
            line(path,"ea431c",U(2,6))
            line(path,"ffaf42",1.7)
    halo(537,255,102,"ff951d")
    oval(537,258,34,4.2,"ffee7e")
    for edge,d in [(0,1),(1280,-1)]:
        for i in range(41):
            x = edge+d*i*14
            y = 169+193*(i/37)**.86+U(-40,37)
            taper((x,518),(x+d*U(-82,32),y),(x,y),U(41,133),"6b2334")
        for j in range(2):
            for i in range(11,-1,-1):
                x = edge+d*(i*48-12+j*23)
                y = 233+159*(i/11)**.85+U(-28,37)+j*43
                basalt(x,y,U(49,79),False)
    mist(413,44,"ff7c2e",121)
    # Lava broken by a dark skin. Gaps in the lower field cool towards the stage.
    glaze = gradient(ink.Y+grain(26)*6,[(369,"dd4a29"),(417,"cf3222"),
                                        (487,"652c3b"),(527,"38273a"),(620,"24243b")])
    band = np.clip((ink.Y-366)/68,0,1)[:,:,None]
    ink.layer(np.asarray(ink.im)*(1-band)+glaze*band)
    for j in range(460):
        y = U(409,571)
        light = "ff9c47" if y<476 else "a3493f"
        leaf(U(0,1120),y,.001,U(22,147),U(.46,3.1),
             rgb(C([light,"1e1f37","55243d"]),U(23,85)),U(-5,5))
    for i in range(26):
        x = U(194,905)
        y = U(407,548)
        w = U(18,84)
        poly([(x-w*.6,y),(x-w*.25,y-w*.12),(x+w*.31,y-w*.16),
              (x+w*.56,y),(x,y+w*.02)],"402434")
        line([(x-w*.54,y+1),(x+w*.59,y)],rgb("ffa952",93))
    for edge, d in [(0,1),(1280,-1)]:
        for i in range(7,-1,-1):
            x = edge+d*i*59
            y = 327+i*39+U(-36,31)
            basalt(x,y,U(68,101),True)
        for i in range(5):
            x = edge+d*i*89
            y = 211+i*121+U(-56,39)
            basalt(x,y,124,True)
        for i in range(17):
            x = edge+d*U(0,301)
            y = 656
            taper((x,y),(x+d*U(18,49),y-136),(x+d*U(58,84),y-U(105,221)),
                  U(21,69),"10192b")
    # Split copper horns mark the furnace entrance. Gold links echo the ibex.
    for x, y, d in [(119,329,1),(1077,273,-1)]:
        poly([(x-41,y+9),(x-38,y-4),(x+38,y-4),(x+54,y+114),
              (x+14,y+97),(x-24,y+135)], "251b33")
        for i in range(5):
            y0 = y+18*i
            line([(x-26,y0),(x,y0+12),(x+31,y0)],"ae5237",2.3)
            line([(x-19,y0),(x,y0+6),(x+25,y0)],"6a3c3b",1)
        for side in [-1,1]:
            a = (x+side*4,y)
            b = (x+side*126,y-72)
            c = (x+side*43,y-143)
            for k in range(22):
                xx = c[0]+side*k*3
                yy = c[1]+8-k*9
                oval(xx,yy,3.9,7.8,"132035")
                oval(xx,yy,2.1,4.9,"994338")
            taper(a,b,c,22,"151c31")
            taper(a,b,c,15,"613037")
            taper((x+side*6,y-1),(x+side*107,y-69),c,5,"ee7b40")
            for k in range(14):
                t = k/16
                u = 1-t
                xx = a[0]*u*u+b[0]*2*u*t+c[0]*t*t
                yy = a[1]*u*u+b[1]*2*u*t+c[1]*t*t
                line([(xx+side*18*u,yy+7*u),(xx-side*15*u,yy-10*u)],"201c32",.8+3*u)
        for size, color in [(37,"211b2d"),(25,"cd5a2c"),(10,"ffce53")]:
            poly([(x-size,y),(x,y-size*.92),(x+size,y),(x,y+size*.92)],color)
        halo(x,y,49,"ff8a2e")
        for i in range(26):
            h = U(16,54)
            a = U(-2.5,-1.13)
            leaf(x+U(-51,48),y+93,a,h,h*.066,"212036",-7,"924036")
    dust(140,188,882,232,385,"ffbb54")


def silk(x, y, w, h, color, rays=16):
    """A radial warp with a single spiral of sagging silk."""
    phase = U(.1, .49)
    def p(i,r):
        a = i/rays*TAU+phase
        return x+w*r*cos(a), y+h*r*sin(a)
    for i in range(rays):
        line([(x,y),p(i,U(1.1,1.8))], rgb(color,113), 1)
    for n in range(rays*10):
        a, b = p(n,n/(rays*10)), p(n+1,(n+1)/(rays*10))
        if U(0,1)>.97:
            continue
        path = []
        for k in range(11):
            t = k/10
            q = 1-.086*sin(pi*t)
            path.append((x+(a[0]+(b[0]-a[0])*t-x)*q,
                         y+(a[1]+(b[1]-a[1])*t-y)*q+sin(pi*t)*.023*h))
        line(path,rgb(color,U(49,155)),.91)
        if n%9==0:
            u,v = path[6]
            oval(u,v+1,1.7,2.1,rgb(color,129))


def bole(x, y, w, dark, lit, near=False):
    reach = 1 if x<554 else -1
    def p(a,b):
        return x+reach*a*w, y+b*w
    taper(p(.09,.95),p(-.65,-2.1),p(.14,-9.3),w*.82,dark)
    for i in range(8):
        taper(p(U(-.37,.47),-1.4),p(U(-.4,.75),-.22),
              p(U(-1.74,1.94),U(.56,1.16)),w*U(.12,.45),dark)
    for i in range(13):
        a = U(.31,.55)
        taper(p(a,-.068),p(a-.45,-1.64),p(a-.33,-5.21),w*U(.009,.042),
              rgb(lit,U(46,145)))
    for i in range(7):
        t = U(-5.2,-2.8)
        end = p(U(1.18,3.72)*(-1 if i%3==0 else 1), t-U(.66,2.8))
        knot = p(U(.11,.83),t-.29)
        taper(p(-.28,t+.92),knot,end,w*U(.15,.37),dark)
        if near:
            line([knot,end],rgb(lit,76),w*.017)
            for j in range(22):
                leaf(end[0]+U(-43,43),end[1]+U(-21,17),U(-.1,2.9),U(25,81),
                     U(3,11),dark,12,lit)


def cocoon(x, y, h):
    halo(x,y,h*1.14,"f48055")
    line([(x,0),(x,y)],"78517c",1.9)
    line([(x+1,0),(x+1,y)],"bea2ab",.6)
    for t in [.73,.87,.93]:
        star(x,y*t,h*.067,"f5cca2")
    def p(a,b):
        return x+a*h,y+b*h
    leaf(*p(0,.56),-pi/2,1.22*h,h*.31,"633453",0)
    leaf(*p(0,.5),-pi/2,h,h*.24,"fe9d60",0)
    leaf(*p(0,.42),-pi/2,.76*h,h*.152,"ffe4a5",0)
    for i in range(17):
        t = i/16
        v = t*1.04-.54
        w = sin(pi*t)*.28
        for side in [-1,1]:
            taper(p(w*side,v),p(-.18*side,v+.071),p(-w*side,v+.193),
                  h*.029, C(["924160","ffd09a","bc6a65"]))


def loom():
    wash([(0,"241f42"),(118,"562d75"),(240,"7f478e"),(363,"563977"),
          (560,"253159"),(670,"121d36")],537,275,283,121,[66,59,29])
    for j in range(43):
        x = U(28,1240)
        w = U(18,47)
        poly([(x,0),(x+w,0),(x+25+w*1.38,694),(x+28,694)],
             rgb("422f6c",U(25,84)))
    for j in range(3):
        for i in range(21):
            x = U(-90,1320)
            w = U(43,77)
            if abs(x-546)<155:
                continue
            bole(x,U(374,410),w,"613574","9b6794")
    fog = gradient(ink.Y+grain(24)*8,[(331,"764e8e"),(443,"4d376f"),(575,"1b2c4f")])
    k = np.clip((ink.Y-302)/90,0,1)[:, :, None]
    ink.layer(np.asarray(ink.im)*(1-k)+fog*k)
    mist(417,53,"ce8fda")
    for i in range(110):
        x = U(12,1278)
        y = U(451,498)
        leaf(x,y,U(-2.46,-.86),U(23,93),U(1,14),"352755",U(-8,5))
    mist(461,39,"af5ca9")
    silk(530,225,195,178,"ffe4bb")
    for x,y,w in [(147,421,83),(322,466,71),(858,413,84),(1012,428,77)]:
        bole(x,y,w,"35224e","87527a",True)
    # Night-blooming violet shelf fungi mark the approach to the gallery.
    for x,y,w in [(69,598,152),(173,516,148),(1054,526,184),(1268,611,149)]:
        bole(x,y,w,"161932","774473",True)
        for i in range(12):
            r = U(.083,.23)*w
            px, py = x+U(.196,.354)*w,y-U(.44,1.91)*w
            cap = [(px+r*cos(t),py-r*.423*sin(t)) for t in np.linspace(0,pi,24)]
            taper((px,py),(px-r*.72,py+r*.4),(px-r*1.67,py+r*.58),r*.28,"431d4c")
            poly(cap,"783566")
            line(cap,"c26a80",.85)
            oval(px,py,r,r*.19,"8d4574")
            oval(px,py,r*.94,r*.145,"4d2956")
            for j in range(10):
                line([(px,py),(px+cos(j*.31)*r*.86,py+r*.12*sin(j*.31))],"c7597b",.65)
            for j in range(7):
                oval(px+r*U(-.51,.55),py-r*U(.22,.36),r*.067,r*.041,"d39199")
    for i in range(3):
        mist(544+i*31,57,"803e8c")
    for a,b,h in [(250,92,132),(66,260,93),(392,721,63),(864,1062,61)]:
        for j in range(4):
            path = [(a+(b-a)*t,123+4*h*t*(1-t)+j*3) for t in np.linspace(0,1,51)]
            line(path,rgb("ca98bc",U(72,158)),U(.6,1.7))
            for px,py in path[6::9]:
                oval(px,py+2,1.4,2.3,"c49ac7")
    for x,y,h in [(91,262,47),(176,312,63),(331,239,43),(780,201,44),(930,299,53),
                  (1009,204,33),(1169,258,68)]:
        cocoon(x,y,h)
    silk(211,217,135,138,"e0a7dd",11)
    silk(924,216,95,141,"dfa7da",12)
    for edge, direction in [(0,1),(1280,-1)]:
        for j in range(180):
            x = edge+direction*U(-60,529)
            h = U(48,233)*(1-abs(x-edge)/670)
            a = U(-2.63,-.54)
            c = C(["131b36","1b1c3a","281e47","382055"])
            if j%4:
                leaf(x,640,a,h,h*.094,c,U(-33,39),"4b2d67")
            else:
                sprig(x,621,a,h,direction*h*.62,c,"532957")
    for x,y in [(46,114),(242,103),(379,79),(826,75),(1100,68)]:
        for j in range(5):
            a = U(-29,28)
            h = U(62,146)
            sprig(x+a,y+U(-25,8),1.58,h,a,"272142","9d4876")
    dust(64,126,1083,343,349,"ffaf8f")


def crystal(x, y, length, a):
    def p(t,u):
        return x+length*(t*cos(a)-u*sin(a)),y+length*(t*sin(a)+u*cos(a))
    w = U(.091,.149)
    tip = p(1,0)
    left, center, right = p(.83,-w),p(.736,-w*.21),p(.87,w)
    base = [p(0,-w),p(0,-w*.21),p(0,w)]
    poly([left,tip,center],"8ddacb")
    poly([right,tip,center],"376891")
    poly([left,center,base[1],base[0]],"29496a")
    poly([right,center,base[1],base[2]],"122c53")
    for j, shade in [(0,"466185"),(1,"335378")]:
        poly([base[j],p(.48+U(-.21,.09),w*(-.21 if j==0 else 1)),
              p(.28,w*(-1 if j==0 else -.21))],shade)
    line([base[0],left,tip,right],"56b2c0",1)
    line([left,center,tip],"9edccc",1.1)
    line([base[1],center,right],"42768d",1)
    for i in range(14):
        v = U(-w,w)
        u = U(.076,.72)
        line([p(u,v),p(u+U(.01,.083),v)],rgb("6dcfca",U(22,98)),1)
    for i in range(6):
        u = U(.52,.73)
        line([p(u,-w),p(u-.095,-w*.21),p(u+.064,w)],rgb("7ec5d0",U(29,95)),1)


def prism():
    # Broad northern lights dissolve into the snow line.
    haze = grain(30)*4.2
    shade = gradient(ink.Y+haze,[(0,"051133"),(171,"154e86"),(247,"398cbc"),
                                  (311,"bba5ce"),(380,"efd5b3")])
    x = ink.X
    for shift, color in [(-88,[28,136,50]),(-22,[20,71,38]),(7,[96,21,47])]:
        h = ink.Y-198-shift-62*np.sin(x*.008+shift*.02)-17*np.cos(x*.021)
        curtains = np.clip(1+.62*np.cos(x*.099+np.sin(x*.071))+.25*np.cos(x*.65),0,1.6)
        strength = np.exp(-np.where(h>0,h/10,-h/69))*(.58+.42*curtains)
        shade += strength[:,:,None]*color
    ink.layer(shade)
    dust(25,83,1209,229,680,"fff4cb")
    # Sharp folded peaks with one snow face turned into the sun.
    for i in range(2):
        for j in range(15):
            x = j*91+U(-34,43)
            height = max(47,U(76,156)-101*i+abs(x-560)*.21)
            top = (x,397-height)
            left = (x-height*1.12,393)
            right = (x+height*.97,391)
            dark,lit,white = [("6277ac","8ba9d0","ffe5c2"),
                              ("315289","5783ad","afdcdd")][i]
            poly([left,top,right],dark)
            foot = (x+U(-47,49),396)
            poly([foot,top,right],lit)
            for k in range(11):
                dx = U(-height, height*.91)
                tip = (x+dx,394)
                taper((x+dx*.16,397-height*.84),
                      (x+dx*.51+U(-17,17),397-height*.49),tip,U(2,11),
                      rgb(C([lit,dark]),U(62,207)))
            snow = [(x+height*u,397-height*v) for u,v in
                    [(-.34,.696),(0,1),(.261,.729),(.119,.807),(.147,.671),
                     (.041,.819),(.019,.702),(-.044,.863),(-.27,.594),(-.22,.757)]]
            poly(snow,white)
            poly([top,(x-height*.044,397-height*.863),snow[8],snow[9],snow[0]],"bdd9ee")
            for k in range(7):
                v = U(.07,.28)
                d = C([-1,1])
                start = (x+height*v*d*.58,397-height*(1-v*.95))
                end = (x+height*v*d*1.73,397-height*(1-v*U(1.78,2.6)))
                taper(start,(start[0]-height*.017,end[1]-height*.036),
                      end,height*.018,rgb(white,137))
    mist(352,39,"ffc1c6",152)
    # A suspended ice lens and an instrument to track its changing declination.
    cx, cy = 539, 246
    def p(i,r):
        a = TAU*i/6-pi*.5
        return cx+r*cos(a),cy+r*sin(a)
    halo(cx,cy,139,"83f4df")
    for r in [79,87,113]:
        line([p(i/24,r) for i in range(145)],rgb("ccffff",129),1)
    for i in range(60):
        line([p(i*.1,79),p(i*.1,(94 if i%5==0 else 87))],"f7e9bb",.8)
    for i in range(6):
        star(*p(i,96),3,"fffbcc")
        poly([p(i,66),p(i+1,66),p(i+.5,35)],["d7fcfa","b6f9e8","cffbf4"][i%3])
        poly([p(i,66),p(i-.5,35),p(i+.5,35)],["8bf4e8","83a9e9","78ddfa"][i%3])
        poly([p(i+.5,35),p(i+1.5,35),(cx,cy)],["fff6e4","eeffff","f4fffa"][i%3])
    line([p(i,66) for i in range(7)],"fff7e1",2)
    # The frozen lake reflects the entire painting above the horizon.
    rows = np.random.default_rng(601)
    ripples = 3.7*rows.normal(size=ink.Y.shape)+2.8*grain(22)+.92*grain(3)
    surface = np.asarray(ink.im)
    sample = np.clip(((772-ink.Y+ripples)*ink.S).astype(int),0,len(surface)-1)
    reflection = surface[sample,np.arange(surface.shape[1])]
    depth = np.clip(.34+(ink.Y-386)/405,.32,.88)[:,:,None]
    surface = np.where((ink.Y>386)[:,:,None],reflection*(1-depth)+depth*[9,38,79],surface)
    ink.layer(surface)
    for i in range(170):
        leaf(U(-15,1210),U(386,601),.0,U(4,139),U(.5,2),rgb("c4f4fa",U(8,74)))
    for j in range(25):
        x,y = U(145,1110),U(389,479)
        w = U(4,36)
        poly([(x-w,y),(x-w*.38,y-w*.2),(x+.52*w,y-.16*w),(x+w,y),
              (x+.41*w,y+w*.05)],"395973")
        line([(x-w,y),(x-w*.38,y-w*.2),(x+.52*w,y-.16*w)],"7595bb",.8)
    for edge, sign in [(0,1),(1280,-1)]:
        for i in range(9):
            x = edge+sign*U(0,355)
            y = U(394,434)
            oval(x,y,53,4,"314566")
            oval(x,y,51,2,"6597aa")
            for j in range(3):
                crystal(x,y,U(34,136),U(-2.3,-1.2))
        for i in range(12):
            crystal(edge+sign*i*22,571,U(102,409)-13*i,-pi/2+sign*U(-.3,.72))
        for i in range(37):
            crystal(edge+sign*U(-50,336),666,U(66,250),-pi/2+sign*U(-.6,.95))
        for i in range(9):
            crystal(edge+sign*i*24,-7,U(106,268),pi/2-sign*U(-.23,.55))
    dust(60,126,1161,326,226,"adffff")


def pagoda(x,y,w,n):
    """Roofs curl back into the wind. The plinth is a shard of floating rock."""
    def p(a,b):
        return x+w*a,y+w*b
    for j in range(18):
        u = -.57+j/15
        v = U(.59,1.7)-abs(u)*.74
        taper(p(u,0),p(.68*u,v*.78),p(.28*u,v),U(.1,.27)*w,
              C(["102735","133443","1c4250","102237"]))
        line([p(u,0),p(u*.6,v*.54)],"486354",w*.013)
    for j in range(23):
        a = U(-.58,.58)
        leaf(*p(a,.02),U(-2.7,-.6),w*U(.04,.26),w*.04,"153036",w*.065,"587950")
    for j in range(10):
        a = U(-.48,.54)
        for h in range(1,12):
            u = a+sin(h*.54)*.041
            v = h*.052
            leaf(*p(u,v),.69 if h%2 else 2.43,w*.17,w*.034,
                 C(["1e4248","49715c","294546"]),2,"768454")
    for j in range(n):
        s = 1-j*.093
        b = -j*.41
        def q(u,v):
            return p(u*s,v*.91+b)
        poly([q(-.4,0),q(.4,0),q(.4,-.35),q(-.4,-.35)],"372532")
        for u in [-.31,-.19,-.07,.07,.19,.31]:
            line([q(u,-.26),q(u,-.04)],"c85236",.068*w)
            line([q(u,-.219),q(u,-.08)],C(["ffcf6d","ff9d51","2e3641"]),w*.045)
        for v in [0,-.29]:
            line([q(-.56,v),q(.56,v)],"192239",.082*w)
            line([q(-.53,v-.035),q(.53,v-.035)],"cd663e",.021*w)
        for d in [-1,1]:
            roof = [q(u*d,v) for u,v in [(0,-.27),(.49,-.29),(.79,-.48),
                    (.49,-.437),(.27,-.505),(0,-.727)]]
            poly(roof,"112739")
            line(roof[:3],"b67d3a",.023*w)
            line(roof[2:],"41817b",.018*w)
            taper(q(d*.71,-.41),q(d*.84,-.48),q(d*.86,-.59),
                  .025*w,"ffbc50")
            for step in range(1,5):
                line([q(0,-.698), q(.26*d,-.472),
                      q(d*step*.135,-.31-step*.009)],"344c4a",.009*w)
    line([p(0,-n*.41-.21),p(0,-n*.41-.67)],"382834",.03*w)
    for i in range(3):
        oval(*p(0,-n*.41-.42-i*.08),w*(.073-.014*i),w*.021,"dea743")


def skybridge(x0,y0,x1,y1,sag,depth):
    def p(t,h):
        return x0+(x1-x0)*t, y0+(y1-y0)*t+sag*4*t*(1-t)+h*depth
    count = int((x1-x0)/(18*depth))
    for i in range(count+1):
        a = i/count
        x,y = p(a,-27)
        line([p(a,-27),p(a,8)],"162734",depth*5.2)
        line([p(a,-24),p(a,2)],"a93f32",depth*2.9)
        oval(x,y,depth*3,depth*4,"cd8f45")
        if i%4==2:
            x,y = p(a,5)
            taper((x,y),(x+9*depth,y+27*depth),(x+42*depth,y+34*depth),
                  7*depth,"8a4236")
    for j, w, color in [(-19,5,"102d37"),(-20,2,"bd4f32"),(-10,2,"713835"),
                          (1,10,"0d2233"),(-3,1.8,"d2934a")]:
        line([p(i/93,j) for i in range(94)],color,w*depth)


def tempest():
    x,y = ink.X-542,ink.Y-242
    r = np.hypot(x*.82,y*1.12)
    a = np.arctan2(y*1.12,x*.82)
    spirals = .48*np.cos(a*6+.055*r)+.18*np.cos(a*12+.102*r)
    chop = grain(27)*6+grain(6)*1.8
    sky = gradient(r+spirals*np.minimum(r*.24,73)+chop,[
         (32,"fffcc1"),(59,"ffd877"),(84,"e99751"),(124,"718560"),
         (179,"32786c"),(269,"195264"),(430,"10253a")])
    ink.layer(sky)
    # Broken brushstrokes curl around the incandescent eye in a single direction.
    def spin(r,a):
        return 542+r*cos(a)/.82,242+r*sin(a)/1.12
    for i in range(1924):
        a = U(-pi,pi)
        r = U(41,456)
        h = U(.033,.67)
        c = C(["ffe086","ffeaaa","ffc15f"] if r<123 else
              ["ffc568","fbb15c","81caa0","97ebbd","0e3844"])
        taper(spin(r,a),spin(r+44*h,a+h*.54),spin(r+110*h,a+h),
              U(.41,4.51),rgb(c,U(13,83)))
    for i in range(88):
        a = i*TAU/88
        line([spin(37,a),spin(46 if i%4 else 55,a)], "fffdc9",1)
    line([spin(45,i*TAU/128) for i in range(129)],"fffab4",1)
    halo(542,242,138,"fff19c")
    # Lightning illuminates the rock from behind.
    for x0,y0,x1,y1 in [(358,162,409,356),(745,167,652,331),(267,203,383,392)]:
        path = [(x0+(x1-x0)*t+U(-29,23),y0+(y1-y0)*t) for t in np.linspace(0,1,14)]
        for w,alpha in [(11,30),(4,65),(1.34,172)]:
            line(path,rgb("fffcc1",alpha),w)
        for j in [3,7]:
            x,y = path[j]
            line([(x,y),(x-21,y+8),(x-28,y+25),(x-51,y+37)],rgb("fffadb",137),1)
    for j in range(73):
        x = U(-42,1270)
        y = U(329,459)+82-abs(x-543)*.26
        taper((x,701),(x+U(-56,45),y),(x,y),U(33,115),"1d4a51")
    mist(389,69,"c0ca8e",169)
    skybridge(250,287,506,388,33,.51)
    skybridge(471,395,838,281,28,.48)
    pagoda(485,392,41,2)
    pagoda(795,321,64,3)
    pagoda(240,302,58,2)
    pagoda(384,344,43,2)
    # Wind in the chasm. The central span carries the migration off the page.
    k = np.clip((ink.Y-339)/158,0,1)[:,:,None]
    cloud = gradient(ink.Y+grain(21)*7,[(340,"7aa476"),(439,"245963"),(573,"0b2a49")])
    ink.layer(np.asarray(ink.im)*(1-k)+cloud*k)
    mist(451,111,"aad6aa")
    skybridge(142,334,922,337,123,1)
    skybridge(916,334,1310,256,93,1)
    pagoda(932,349,108,4)
    pagoda(115,342,117,3)
    for edge,d in [(0,1),(1280,-1)]:
        for i in range(56):
            x = edge+d*U(-18,383)
            y = 337+.83*abs(x-edge)+U(-71,31)
            taper((x,763),(x-d*34,y+77),(x,y),U(32,68),
                  C(["132635","0f2234","133443"]))
        for i in range(28):
            x = edge+d*U(-61,255)
            h = U(94,211)
            sprig(x,654,U(-2.33,-1.29),h,d*U(62,109),"0c2332","395548")
    shade = np.clip((ink.Y-386)/54,0,1)*np.clip((525-ink.Y)/79,0,1)
    sky = np.asarray(ink.im)
    ink.layer(sky+shade[:,:,None]*([18,62,78]-sky)*.42)
    for i in range(600):
        x = U(28,1246)
        y = U(80,540)
        line([(x,y),(x+U(6,39),y+U(1,9))],rgb("f5ffb9",U(14,53)),.71)
    for i in range(60):
        x = U(123,911)
        y = U(159,384)
        leaf(x,y,U(-.54,.37),U(4,13),U(1,3),C(["ffb953","d66937","713937"]),1)


PLATES = [brine, flint, loom, prism, tempest]

if __name__ == "__main__":
    for i, draw in enumerate(PLATES):
        name = draw.__name__
        if len(sys.argv)>1 and name not in sys.argv[1:]:
            continue
        ink.seed(1232+i)
        ink.start(1280,720,1.5)
        draw()
        settle(name)
