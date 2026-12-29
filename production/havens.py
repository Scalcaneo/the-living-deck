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


PLATES = [brine]

if __name__ == "__main__":
    for i, draw in enumerate(PLATES):
        name = draw.__name__
        if len(sys.argv)>1 and name not in sys.argv[1:]:
            continue
        ink.seed(1232+i)
        ink.start(1280,720,1.5)
        draw()
        settle(name)
