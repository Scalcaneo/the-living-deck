"""Rookery at dawn. Repaint in the project root with python3 production/rookery.py."""
import math
import numpy as np

import landscape as ink
from landscape import (C, U, cos, gradient, grain, leaf, line, oval, pi, poly,
                       pt, rgb, sin, sprig, star, taper)


def sky():
    x, y = ink.X - 580, ink.Y - 319
    d = np.hypot(x, y)
    clouds = grain(42) * 6 + grain(12) * 1.5
    color = gradient(y+clouds, [(-320, "091f35"), (-212, "25334e"), (-138, "613a59"),
                                (-80, "b75960"), (-37, "e87760"), (5, "ffae6b"),
                                (64, "db7568"), (190, "533553")])
    # Half a gilded compass rises from the haze. Alternate flat and striated rays.
    beams = np.arctan2(x, -y)*16
    glaze = .84 + .095*np.cos(beams) + .037*np.sin(beams*5) + .05*(np.cos(beams) > .5)
    color += (np.exp(-(d/222)**2)*glaze)[:, :, None]*[89, 86, 23]
    color += np.exp(-np.abs(d-50)/19)[:, :, None]*[24, 39, 34]
    disc = gradient(y+clouds*.2, [(-44, "fffedb"), (35, "ffd775")])
    ink.layer(np.where((d < 50)[:, :, None], disc, color))
    for j in [53, 69, 74, 108]:
        ink.pen.ellipse([pt(580-j, 319-j), pt(580+j, 319+j)], outline=rgb("ffeb94", 136))
    for i in range(41):
        a = pi*i/40
        def p(k):
            return 580+cos(a)*k, 319-sin(a)*k
        line([p(69), p(80 if i%4 == 0 else 74)], rgb("fff3b8", 184), .7)
        if i%4 == 0:
            star(*p(84), 2.8, "ffedab")
    for i in range(110):
        x0, y0 = U(162, 990), U(107, 258)
        if i%14:
            oval(x0, y0, .55, .5, rgb("ffce85", U(54, 150)))
        else:
            star(x0, y0, U(1.2, 2.6), rgb("ffc47d", 162))
    for x0, y0, w in [(226, 231, 290), (402, 191, 125), (580, 242, 240),
                      (737, 201, 253), (668, 286, 310), (365, 301, 206)]:
        for i in range(46):
            x1 = x0 + U(0, w*.7)
            y1 = y0 + U(-12, 9)*sin((x1-x0)/w*pi)
            leaf(x1, y1, -.014, w*U(.07, .53), U(.3, 3.4), rgb("ffbe86", U(5, 51)), U(-3, 2))


def ridges():
    for y, h, col in [(322, 26, "ee946d"), (337, 36, "d67761"),
                      (362, 41, "af5a60"), (411, 47, "764260")]:
        phase = U(0, pi)
        outline = []
        for x in range(0, 1281, 3):
            u = phase+x*.016
            z = .43*sin(u)+.27*sin(u*2.9)+.088*sin(u*7.34)+.044*sin(u*13.78)
            outline.append((x, y+z*h-abs(x-572)*.22+U(-2, 2)))
        poly(outline+[(1280, 720), (0, 720)], col)
        for i in range(22):
            leaf(U(140, 942), y+U(11, 35), .016, U(54, 230), U(.55, 4.2),
                 rgb("ffd480", U(11, 54)), U(-4, 3))


def flight():
    # The small swallow flock frames the bell tower instead of crossing Lio's lane.
    for x, y, w, d in [(425, 257, 9, 1), (454, 245, 7, -1), (490, 250, 6, 1),
                       (508, 269, 6, 1), (529, 278, 3, -1), (547, 280, 4, 1),
                       (613, 291, 6, 1), (635, 283, 5, -1), (660, 262, 8, 1),
                       (691, 247, 5, -1), (711, 252, 4, 1)]:
        for side in [-1, 1]:
            taper((x, y), (x+side*w*.41, y-w*d*.75), (x+side*w, y-w*d*.44), w*.138, "422f49")
        taper((x, y), (x+1, y+w*.24), (x+2, y+w*.35), w*.15, "422f49")


def bell(x, y, width, light=1):
    """Cast crown to flared lip, engraved shoulder and sunlit bronze rim."""
    def p(u, v):
        return x+u*width*light, y+v*width
    shadow, patina = "152538", "343045"
    oval(*p(0, 0), .097*width, .11*width, shadow)
    oval(*p(.01, 0), .052*width, .054*width, patina)
    profile = [(.03, .05), (.16, .09), (.26, .19), (.28, .29),
               (.31, .53), (.36, .68), (.47, .80), (.48, .86)]
    poly([p(a, b) for a, b in profile]+[p(-a, b) for a, b in profile[::-1]], shadow)
    for a0, a1, color in [(-.56, .14, "2e2a40"), (.14, .51, "493143"),
                          (.51, .86, "844244"), (.86, 1, "db8055")]:
        poly([p(a*a0, b) for a, b in profile]+[p(a*a1, b) for a, b in profile[::-1]], color)
    for v, w in [(.18, .234), (.23, .293), (.25, .293), (.63, .37), (.76, .465), (.8, .48)]:
        line([p(-w, v), p(0, v-.04), p(w, v)], shadow, width*.032)
        line([p(-w*.36, v-.056), p(0, v-.057), p(w, v-.017)], "d88550", width*.012)
    oval(*p(0, .86), width*.49, width*.083, "b66446")
    oval(*p(-.014, .872), width*.457, width*.069, "0b1c30")
    oval(*p(0, .924), width*.093, width*.083, patina)
    oval(*p(.057, .936), width*.036, width*.048, "9b5a43")
    if width < 24:
        return
    for j in [-1, 1]:
        line([p(j*.19, .42), p(j*.057, .43), p(0, .56), p(-j*.044, .44), p(-j*.18, .42)],
             "9e5740", width*.012)
        line([p(0, .27), p(j*.066, .421)], "ab664b", width*.012)
        leaf(*p(j*.068, .43), j*light*.52-1.57, width*.11, width*.019, "b87647")
    star(*p(.0, .416), width*.051, "efb769")
    line([p(a, b) for a, b in profile], "ffc77e", width*.012)


def roof(x, y, w, h, dark, bright, rim):
    # Contrasting facets catch the light on the side facing sunrise.
    def p(u, v):
        return x+u*w*(1 if x < 580 else -1), y+v*w
    poly([p(-.72, -.08), p(-.42, -.18), p(-.23, -.43), p(0, -h),
          p(.24, -.39), p(.48, -.16), p(.72, -.08), p(.2, .07)], dark)
    poly([p(.2, .07), p(0, -h), p(.23, -.42), p(.48, -.16), p(.72, -.08)], bright)
    for u in [-.57, -.28, -.04, .2, .43, .71]:
        line([p(0, -h), p(u*.39, -.37), p(u, .07-abs(u-.2)*.2)], rgb(rim, 119), w*.013)
    line([p(-.72, -.08), p(.2, .07), p(.72, -.08)], rim, w*.022)
    line([p(.72, -.08), p(.48, -.16), p(.23, -.42), p(0, -h)], rim, w*.01)


def tower(x, y, w, tall=False):
    dark, face, lit, rim = ("24243d", "343044", "944852", "ef995d") if tall else (
        "58344e", "754054", "c45a56", "feaf69")
    def p(u, v):
        return x+u*w*(1 if x < 580 else -1), y+v*w
    roof_y = -.78 if tall else -.46
    flare = 1.08 if tall else .72
    # Stone plinths vanish in the chasm below.
    poly([p(-.43, 0), p(.43, 0), p(.54, 720/w), p(-.54, 720/w)], face)
    poly([p(.15, 0), p(.43, 0), p(.54, 720/w), p(.15, 720/w)], lit)
    for row in range(18):
        v = .11+row*.17
        line([p(-.41, v), p(.15, v+.072), p(.41, v)], rgb(dark, 140), w*.011)
        if row%3 == 0:
            for u in [-.29, -.091, .03, .29]:
                a, b = p(u, v+.12)
                fill = "ffd382" if U(0, 1) < .46 else dark
                oval(a, b, .039*w, .042*w, dark)
                if fill == "ffd382":
                    oval(a,b+.024*w,w*.106,w*.16,rgb("ff9a42",31))
                    oval(a,b+.024*w,w*.071,w*.091,rgb("ffbe61",37))
                line([(a,b), (a, b+w*.077)], fill, w*.057)
    for u in [-.43, .15, .43]:
        line([p(u, 0), p(u*1.08, 4.0)], dark, w*.045)
    for u in [-.41, -.34, .35, .42]:
        line([p(u, .0), p(u, roof_y)], dark, .054*w)
    for u in [-.3, .3]:
        line([p(u, roof_y), p(u*.43, roof_y+.16*roof_y/-.6)], dark, w*.065)
    if tall:
        line([p(0, roof_y), p(0, -.61)], dark, 2)
        bell(*p(0, -.62), w*.56, 1 if x < 580 else -1)
    else:
        oval(*p(0, -.24), w*.147, w*.2, dark)
    for v in [.02, .13, 1.26]:
        line([p(-.62, v-.076), p(.1, v), p(.62, v-.076)], dark, w*.073)
        line([p(-.62, v-.107), p(.1, v-.031), p(.62, v-.107)], rim, w*.013)
    roof(x, y+roof_y*w, w*.89, flare, dark, face, rim)
    tip = roof_y-.89*flare
    line([p(0, tip), p(0, tip-.22)], dark, w*.024)
    oval(*p(0, tip-.18), w*.036, w*.036, rim)
    if tall:
        a, b = p(0, tip-.18)
        taper((a,b), (a-w*.4,b-w*.16), (a-w*.83,b+w*.07), w*.045, "943a42")
        taper((a,b+2), (a-w*.27,b-w*.06), (a-w*.55,b+w*.16), w*.032, "dc6e4c")


def bridge(x0,y0,x1,y1,drop,depth=1):
    def p(t, gap=0):
        return x0+(x1-x0)*t, y0+(y1-y0)*t+4*t*(1-t)*drop+gap*depth
    base = "68384e" if depth < 1 else "28223b"
    for offset, width in [(-15, 1), (0, 4), (-3, .7)]:
        line([p(i/64, offset) for i in range(65)], base if offset!=-3 else "ca755d", width*depth)
    count = int((x1-x0)/(9*depth))
    for i in range(count):
        t = i/count
        line([p(t, -17), p(t, 2)], base, 1.4*depth)
        if i%2 == 0:
            line([p(t, 1), p((i+.85)/count, -15)], base, .72*depth)
        if i%6==2:
            x,y = p(t, -19)
            oval(x,y,depth*1.7,depth*2.3,"ffd782")
            oval(x,y,depth*5.4,depth*6.3,rgb("ef9650",43))


def city():
    bridge(448,350,698,347,45,.59)
    bridge(631,360,911,294,57,.71)
    for tower_data in [(378,338,33),(443,346,41),(488,377,24),(546,387,35),(638,361,36),
                       (696,334,38),(747,314,44),(890,342,47),(936,306,56)]:
        tower(*tower_data)
    bridge(174,307,343,343,28)
    bridge(343,352,835,341,99)
    bridge(832,340,1042,259,41)
    tower(343,338,55,True)
    tower(835,330,72,True)
    # The distant roofs dissolve into a blue layer of predawn fog.
    y = ink.Y + 3.6*grain(20)
    fog = gradient(y, [(316,"a45165"), (388,"683b5c"), (434,"40344f"),
                       (496,"253451"), (590,"0e2b40")])
    opacity = np.clip((y-315)/160,0,1)[:, :, None]
    ink.layer(np.array(ink.im)*(1-opacity)+fog*opacity)
    # Slanted sun shafts filtered through suspended dust and the old spires.
    for j in range(22):
        x=U(375,808)
        w=U(17,91)
        dx=U(-220,-79)
        poly([(x,318),(x+w,318),(x+dx+w*2,720),(x+dx,720)],rgb("f0a77d",U(1,5)))
    for i in range(89):
        leaf(U(110,985), U(370,548), -.04, U(53, 321), U(1, 9), rgb("f58777", U(4,14)), U(-8,11))


def overhang():
    def arch(t, off=0):
        return (588+(412+off)*cos(t*pi), 347-(222+off)*sin(t*pi))

    def border(j, col, width):
        a, b = arch(0, j), arch(1, j)
        line([(a[0],720)]+[arch(i/144,j) for i in range(145)]+[(b[0],720)],col,width)

    poly([(-1,-1), (1281,-1), (1281,721), (1000,721)]
         +[arch(i/144) for i in range(145)]+[(176,721),(-1,721)], "102036")
    for j,color,width in [(78,"1f263e",54), (78,"372d3e",31), (74,"26263c",24),
                          (54,"553441",4), (42,"26283f",12), (40,"4e3046",4),
                          (20,"633846",35), (20,"28263e",29), (5,"8c4446",5),
                          (23,"a25b4b",.8), (0,"c87153",1.8)]:
        border(j,color,width)
    for i in range(53):
        t = i/52
        line([arch(t,5),arch(t,36)], "1c243b",3)
        line([arch(t,47),arch(t,92)], "101e34",3)
        line([arch(t+.002,5),arch(t+.002,36)], "995347")
        if i<52:
            t += .5/52
            poly([arch(t, 12),arch(t+.005, 20),arch(t, 29),arch(t-.005,20)],"793e47")
            line([arch(t, 25),arch(t, 14)],"c36951")
            line([arch(t, 58),arch(t, 81)],"4f354c",6)
    # Chiseled blocks and bundled flutes either side of the chamber.
    for side, edge in [(1,176),(-1,1000)]:
        def p(u,v):
            return edge-u*side,v

        for i in range(7):
            y=347+i*44
            line([p(0,y),p(91,y)],"0c192f",4)
            line([p(0,y+3),p(91,y+3)],"593641",1.5)
            for j in range(4,78,9):
                line([p(j,y+4),p(j,y+10+U(4,23))],rgb("0d2335",86),1.6)
        for off,w in [(13,12),(48,13),(72,17),(161,43)]:
            top = 363 if off<150 else -20
            line([p(off,top),p(off,750)],"0b1b2f",w)
            line([p(off-w*.25,top),p(off-w*.25,750)],"272942",w*.53)
            line([p(off-w*.41,top),p(off-w*.41,750)],"5d3e4d",w*.13)
        for off, ht in [(344,16),(328,6),(375,8)]:
            line([p(-9,off),p(90,off)],"121f32",ht+4)
            line([p(-8,off-1),p(91,off-1)],"533242",ht)
            line([p(-9,off-ht*.5),p(91,off-ht*.5)],"b15a49",1.4)
        # Corbels shaped like the beaks carved on the archivists' lecterns.
        for x0 in [21,82]:
            poly([p(x0-18,353),p(x0+18,353),p(x0,408)],"142339")
            poly([p(x0-15,353),p(x0,360),p(x0,401)],"6b3845")
            poly([p(x0+15,353),p(x0,360),p(x0,399)],"3f2941")
            star(*p(x0,363),4.5,"d68057")


def twist_chain(x, y, x2, y2, size):
    length = math.dist((x,y), (x2,y2))
    angle = math.atan2(y2-y, x2-x)

    def p(t,u=0):
        return x+t*cos(angle)-u*sin(angle),y+t*sin(angle)+u*cos(angle)

    line([(x,y),(x2,y2)], "121f32", size*.5)
    for i in range(int(length/size)+1):
        t = size*i
        if i%2:
            line([p(t-.73*size),p(t+.73*size)],"25233a",size*.42)
            line([p(t-.5*size, -.17*size),p(t+.2*size,-.17*size)],"b56953",size*.11)
        else:
            path = [p(t+.77*size*cos(pi*j/9),.39*size*sin(pi*j/9)) for j in range(19)]
            line(path,"0a1b2f",size*.37)
            line(path[10:16],"784249",size*.10)


def pennants(x, y, x2, y2, drop, n):
    def p(t):
        return x+(x2-x)*t, y+(y2-y)*t+drop*4*t*(1-t)
    line([p(i/66) for i in range(67)], "252038", 2)
    line([(a,b-1.3) for a,b in (p(i/66) for i in range(67))], "ad6951", .7)
    for i in range(1, n):
        a,b = p((i+U(-.13,.13))/n)
        if i%6==0:
            line([(a,b), (a,b+12)], "191e36", 2)
            bell(a, b+12, U(14,23))
            continue
        w = U(4,7)
        h = U(20,44)
        col, trim = C([("783448","be6249"), ("af4743","dd7a57"), ("393047","a8544d"),
                       ("ae6247","c78153"), ("b57b55","e39b61")])
        poly([(a-w,b),(a+w,b),(a+.2*w,b+.56*h),(a+w,b+h),(a-.4*w,b+.82*h),
              (a-1.4*w,b+.95*h),(a-1.8*w,b+.48*h)],col)
        poly([(a-w,b),(a+w,b),(a+.2*w,b+.54*h),(a-1.8*w,b+.48*h)],rgb("ffc583",54))
        line([(a+w,b+4),(a+.3*w,b+.51*h),(a+w,b+h)],trim,1)
        line([(a-.7*w,b+.11*h),(a+.48*w,b+.14*h)],trim,1)
        line([(a-.7*w,b+.73*h),(a-.1*w,b+.67*h)],trim,1)


def lantern(x, y, size):
    line([(x, y-size*1.7),(x,y)], "2c2437", 2.4)
    for j in range(69,0,-1):
        # Very soft edges keep the lanterns distinct from the incoming shots.
        oval(x,y,size*j*.078,size*j*.078, rgb("ff8835", (1-j/70)**2*16))

    def p(a,b):
        return x+a*size, y+b*size
    poly([p(-.79,-.9),p(0,-1.38),p(.79,-.9),p(.45,-.73),
          p(.45,.76),p(.74,.81),p(0,1.37),p(-.76,.81),p(-.45,.76),p(-.45,-.75)], "361f31")
    for side in [-1,1]:
        poly([p(side*.06,-.64),p(side*.39,-.76),p(side*.39,.54),p(side*.06,.73)],
             "ffc258" if side==1 else "ffdf87")
    line([p(-.46,-.11),p(.03,.07),p(.49,-.11)], "b75035", 1.5)
    line([p(-.71,-.92),p(-.03,-.71),p(.74,-.92)],"e47048",1.7)
    line([p(0,1.22),p(.0,2.17)],"8d3644",1.5)
    oval(*p(.0,2.11), size*.11,size*.18,"df6e42")


def nest(x, y, w):
    # Crossing stems curve round the empty cup, waxed with reflected light.
    def p(u,v):
        return x+u*w,y+v*w

    shadow = "0d1c2e"
    oval(x,y,w*.431,w*.166,shadow)
    for i in range(32):
        u=U(-.43,.43)
        t=U(-.56,.54)
        d=U(.04,.26)
        taper(p(u,.06),p(u*.83,d),p(t,d*U(.6,1.2)),w*U(.003,.019),shadow)
    for i in range(96):
        height = U(.002,.16)
        a = U(.36,.62)-height
        b = U(.36,.63)-height*.72
        drop = U(.033,.14)+height*.5
        v = U(-.036,.036)
        ends = [p(-a,height-drop+v), p(b,height-drop-v)]
        color = C([shadow,"1d2238","322539","563044","703b41"])
        if i%4 == 0:
            color = C(["be6545","89474a","c47247"])
        taper(ends[i%2],p(U(-.2,.2),height+drop),ends[(i+1)%2],w*U(.002,.011),color)
    for i in range(21):
        u=U(-.41,.41)
        h=U(.11,.28)
        v=U(.018,.15)
        a=U(1.15,2.26)
        color = C([shadow,"1c2135","212338","1a1e32"])
        leaf(*p(u,v),a,h*w,w*.013,color,U(-9,9),"4d2e3f")
        if i%4==0:
            sprig(*p(u,v),a,h*w, -18,color)
    for i in range(3):
        # Dry, striped flight feathers have caught in the outer wall.
        a = -.84-.88*i
        p0 = p([.31,.15,-.28][i], .013)
        length = U(.10,.17)*w
        color = C(["6e3c4a","754047","633643"])
        leaf(*p0,a,length,.118*length,color, length*.055,"c17b55")
        for n in range(4,8):
            def mark(t,v):
                return (p0[0]+(t*cos(a)-v*sin(a))*length,
                        p0[1]+(t*sin(a)+v*cos(a))*length)
            line([mark(n*.09,.136),mark(n*.09+.045,-.056)],shadow, .010*w)


def ivy(x, y, height, drift):
    def p(t):
        return x+t*drift+6*sin(2*pi*t),y+t*height
    line([p(t/30) for t in range(31)],"3d3144",1.6)
    for i in range(16):
        t = i/17
        a,b = p(t)
        side = 1 if i%2 else -1
        shade = C(["282b44","2f3046","4f3345","20233c","0e1a32"])
        leaf(a,b,1.57+side*(.92-t*.56), (1.44-t)*18, (1.44-t)*4.4,
             shade, side*1.5, "70454a")
        if i%3==0:
            oval(a+side*3,b+2,2.1,2.6,"85404b")


def foreground():
    overhang()
    # The main bell hangs between two chains. The keeper stands
    # in the shadow to the right, so only the small bells ring on that side.
    pennants(121,10,434,131,63,16)
    pennants(812,129,1134,49,77,17)
    twist_chain(95, -5, 202, 181, 12)
    twist_chain(278,-8,202,181,12)
    twist_chain(992,-15,975,178,9)
    twist_chain(1073,-15,1049,173,7)
    bell(202,181,126)
    bell(975,178,72,-1)
    bell(1049,173,44,-1)
    pennants(-38,158,170,268,28,10)
    pennants(1079,183,1323,158,21,12)
    for side, x, y, span in [(1,80,335,198), (-1,1185,252,191), (1,137,534,177),
                             (-1,1134,469,252)]:
        for i in range(12):
            z = U(-1,1)
            a = -pi*.5+z*.95
            ht = U(.14, .50)*span
            base = x+z*span*.33
            leaf(base,y,a,ht,ht*.063,C(["152037","1e2940","231e35"]),-z*.22*ht,"472d40")
            if i%3 == 0:
                sprig(base,y,a,ht*.81,side*ht*.28,"08192c","462f3e")
        nest(x,y,span)
    ivy(117,350,91,17)
    ivy(95,349,120,-22)
    ivy(166,352,76,15)
    ivy(1104,269,87,4)
    ivy(1158,272,69,-19)
    lantern(61,260,20)
    lantern(106,287,11)
    lantern(1177,204,12)
    lantern(1119,217,8)
    for j in range(3):
        # Gilded wires run down the nearest piers beneath the shelves.
        for x in [43,1063]:
            a = x+j*14
            line([(a,391),(a,610)],"29223a",1.2)
            star(a,456+cos(j*1.76)*13,3.2,"775043")
    # Tufts and wisps find purchase on the edges of the page.
    for side, x0 in [(1,0),(-1,1280)]:
        for i in range(78):
            x = x0+side*U(0,281)
            h = 187*(1-abs(x-x0)/319)*U(.28,1.12)
            leaf(x,655,-pi*.5+U(-.86,.86),h,h*.056,C(["0b1d30","111e36","152238"]),h*.2*side,
                 "263149")
        for i in range(14):
            x=x0+side*U(0,195)
            sprig(x,648,U(-2.6,-.83),U(44,134),side*22, "09162a", "383046")


def rookery():
    ink.seed(727)
    ink.start(1280,720,1.5)
    sky()
    ridges()
    flight()
    city()
    foreground()
    # Keep headroom for life, music cues and cards. Lio and Vesper read
    # against a cool paper wash, leaving the sunrise higher in the window.
    x, y = ink.X, ink.Y
    edge = np.clip(1-(np.abs(x-580)/783)**4*.53,.62,1.)
    controls = np.clip((y-63)/162,0,1)
    lane = np.clip((y-328)/128,0,1)
    boss = np.exp(-(((x-1150)/220)**4 + ((y-434)/206)**6))
    sky_plate = np.array(ink.im).astype('f')
    # Gradual colour falloff lets the rays dissolve before the floor.
    ink_mask = np.clip((y-430)/148,0,1)
    shadow_color = gradient(y, [(364,"12203a"),(461,"102134"),(608,"0c2537")])
    labels = np.clip(np.abs(x-630)/180-1.62,0,1)*np.clip((193-y)/37,0,1)
    shadow = .71*(1-controls)+lane*.23+boss*.55+ink_mask*.25+.35*labels
    shadow = np.clip(shadow,0,.8)[:, :, None]
    ink.layer(sky_plate*(1-shadow)+shadow*shadow_color)
    ink.publish("rookery", .95, edge)


if __name__ == "__main__":
    rookery()
