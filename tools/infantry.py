"""Generate original, two-resolution patrol meshes. Dimensions are millimetres.

Run with NumPy from the project directory, then use pack_infantry.gd.
Local bone coordinates match the independent joint frames in sentry.gd.
"""
import json
from pathlib import Path
import numpy as np


def pattern(path):
    """Two periodic channels for faded dye and cross-woven fibres."""
    rng = np.random.default_rng(885)
    y, x = np.indices((256,256))
    field = np.zeros_like(x,dtype=float)
    for step in [64,32,16,8,4,2,1]:
        grid = rng.normal(size=(256//step,256//step))
        u, v = x / step, y / step
        a, b = x // step, y // step
        for dx in [0,1]:
            for dy in [0,1]:
                field += grid[(a+dx)%len(grid),(b+dy)%len(grid)]*(1-abs(u-a-dx))*(1-abs(v-b-dy))
    weave = rng.normal(size=x.shape)*.62 + np.cos((x+y)*np.pi/2) + .55*np.sin((x-y)*np.pi/2)
    channels = np.stack([.5+.16*field/field.std(),.5+.16*weave],axis=-1)
    (np.clip(channels,0,1)*255).astype("uint8").tofile(path / "pattern.rg")


TAU = 2 * np.pi
CLOTH, COLLAR, BOOT, HIDE, METAL = "646956", "404b40", "392f27", "523727", "444746"
SKIN, SHADE, HAIR = "c28b6a", "875440", "473129"
EDGE, IRON, GOLD = "998267", "282c2d", "c6ad6d"


def unit(v):
    return v / np.maximum(1e-12, np.linalg.norm(v, axis=-1, keepdims=True))


def rgb(color):
    return np.array(list(bytes.fromhex(color))) / 255


class Mesh:
    def __init__(self, detailed, officer):
        self.high = detailed
        self.officer = officer
        self.courier = False
        self.rng = np.random.default_rng(1944)
        self.bone = 0
        self.points, self.indices = [], []
        self.fabric = "505c50" if officer else CLOTH

    def add(self, p, n, color, faces, light=1.):
        p = np.array(p).reshape(-1, 3)
        n = unit(np.array(n).reshape(-1, 3))
        dye = rgb(color) if isinstance(color, str) else color
        # Slightly darker undersides and deterministic wear on individual seams.
        shade = (.94 + n[:, 1] * .095 + self.rng.normal(0, .022, len(n))) * light
        self.indices.extend((np.asarray(faces).flatten() + len(self.points)).tolist())
        packed = np.column_stack([p / 1000, n, np.clip(dye * shade[:, None], 0, 1),
                                  np.full(len(n), self.bone),
                                  np.full(len(n),.32 if self.bone == 1 and color in
                                          [SKIN, SHADE, "be8768", "b37d60", "b59880"] else 1.),
                                  np.full(len(n),.85 if color in [IRON, METAL, GOLD, EDGE, "4d5346"] else 0.)])
        self.points.extend(packed.round(6).tolist())

    def loft(self, pos, rows, color, count=12, folds=0., square=1., sculpt=None):
        # Each ring defines height, half-width, half-depth, forward shift and shade.
        count = count if self.high else min(count, 6)
        a = TAU * np.arange(count) / count
        shape = lambda x: np.sign(x)*np.abs(x)**square
        rings = []
        for i, (h, w, d, z, _) in enumerate(rows):
            wave = (np.sin(a * 5 + h * .019) + np.cos(a * 3 - .018 * h)) * folds
            rings.append(np.stack([shape(np.sin(a)) * (w + wave),
                                   h + folds * np.sin(2 * a + i) * 1.6,
                                   shape(np.cos(a)) * (d + wave) + z], axis=-1))
        p = np.array(rings)
        if sculpt:
            sculpt(p, a)
        along = np.gradient(p, axis=0)
        around = np.roll(p, -1, axis=1) - np.roll(p, 1, axis=1)
        n = np.cross(around, along)
        k = np.arange((len(p)-1)*count)
        j = np.where(k % count == count-1, k-count+1, k+1)
        self.add(p + pos, n, color, np.column_stack([k, k+count, j, j, k+count, j+count]),
                 np.repeat([r[4] for r in rows], count))

    def oval(self, pos, size, color, count=10):
        arc = np.linspace(-1.54, 1.54, 6 if self.high else 4)
        self.loft(pos, [(size[1]*np.sin(t), size[0]*np.cos(t), size[2]*np.cos(t), 0, 1)
                        for t in arc], color, count)

    def box(self, pos, size, color, roll=0., pitch=0.):
        c, s = np.cos(roll), np.sin(roll)
        x, y = np.cos(pitch), np.sin(pitch)
        basis = np.array([[c,-s*x,s*y], [s,c*x,-c*y], [0,y,x]])
        axis = basis.T * np.array(size)[:, None] / 2
        for i in range(3):
            for sign in [-1, 1]:
                a, b = axis[(i+1)%3], sign * axis[(i+2)%3]
                center = pos + sign*axis[i]
                self.add([center-a-b, center+a-b, center+a+b, center-a+b],
                         [sign*basis[:, i]]*4, color, [0, 2, 1, 0, 3, 2])

    def face(self):
        self.bone = 1
        skin = "be8768" if self.officer else "b37d60"
        def sculpt(p, a):
            front = np.maximum(0, np.cos(a))
            # Eye sockets, nasal ridge, cheekbones and the hollow below the lip.
            for row in range(len(p)):
                x, h = p[row,:,0], p[row,:,1]
                gauss = lambda cx, cy, w, t: np.exp(-((np.abs(x)-cx)/w)**2-((h-cy)/t)**2)
                p[row,:,2] += front*(13*gauss(0,116,13,32)-11*gauss(33,133,22,12)
                                      +8*gauss(43,113,25,14)-4*gauss(0,61,24,7))
        rows = [(38,9,14,60,.59),(44,33,34,47,.74),(56,49,53,31,.81),
                (66,57,61,25,.94),(76,62,70,19,.89),(87,65,77,13,1),
                (99,70,85,3,.96),(114,75,90,0,1.09),(128,74,91,0,.85),
                (134,73,91,-1,.73),(144,75,95,0,.95),(154,76,96,0,.83),
                (176,77,96,0,.64),(208,68,79,0,.42),(232,6,8,0,.43)]
        self.loft((0,0,0),rows if self.high else [rows[i] for i in [0,3,7,12,14]],
                  skin,32,.35,.89,sculpt)
        if self.high:
            self.loft((0,0,0),[(93,5,5,93,.61),(98,13,13,98,.9),(104,12,13,101,1.12),
                                 (116,8,10,96,1),(143,6,5,90,.97)],skin)
            self.oval((0,78,88),(24,3,3),"713f35")
            self.oval((0,74,88),(18,3,3),"b07059")
            for side in [-1,1]:
                s = side
                self.oval((s*74,113,-3),(12,24,16),skin)
                self.oval((s*81,114,1),(6,14,9),SHADE)
                self.oval((s*32,132,81),(20,7,6),SHADE)
                self.oval((s*32,132,85),(13,2.6,3),"b59880")
                self.oval((s*31,132,88),(3,3,2),"352e25")
                self.box((s*32,144,88),(40,6,5),HAIR,-s*.07)
                self.oval((s*10,98,103),(5,3,4),SHADE,7)
                self.box((s*72,128,22),(9,45,16),HAIR)
                if self.courier:
                    continue
                self.box((s*64,100,41),(7,119,11),BOOT,s*-.23,.26)
                self.box((s*46,55,65),(54,10,9),BOOT,s*.54)
            if self.courier:
                self.oval((0,134,-37),(78,78,67),HAIR)
                self.beret()
                return
            self.box((0,42,73),(56,8,9),BOOT)
            self.box((-44,55,72),(12,14,4),EDGE,-.45)
            if self.officer:
                self.oval((0,85,93),(24,5,6),HAIR)
        self.oval((0,134,-37),(78,78,67),HAIR)
        if self.courier:
            self.beret()
            return
        if self.officer:
            # Peaked field cap with a dark visor and an unmarked brass cord.
            self.loft((0,0,0),[(148,83,105,0,.7),(155,86,110,0,1),(191,88,111,0,1)],COLLAR,24)
            self.loft((0,0,0),[(184,86,111,0,.8),(199,106,128,6,.92),
                               (219,98,126,9,1.1),(233,60,70,32,1),(238,2,3,33,1)],
                      self.fabric,24,1.3,1.,lambda p,a: p.__setitem__((slice(1,None),slice(None),1),p[1:,:,1]+17*np.cos(a)))
            self.oval((0,151,85),(88,8,65),IRON,22)
            self.loft((0,0,0),[(161,88,114,0,1),(167,88,114,0,.9)],GOLD,24)
            self.oval((0,182,112),(10,11,4),EDGE)
        else:
            def brim(p,a):
                p[:4,:,1] += (np.cos(a)*20 + 9*np.maximum(np.cos(a),0)) * np.array([1,1,.82,.36])[:,None]
            self.loft((0,0,0),[(125,108,130,-6,.38),(127,119,142,-4,1.2),(133,116,139,-4,.85),
                               (154,106,123,-8,.83),(186,102,118,-6,1),(222,84,94,-5,1.04),
                               (243,56,68,-5,1.07),(252,18,22,-5,1),(253,1,1,-5,1)],
                      "4d5346",28,.2,1.,brim)
            if self.high:
                for s in [-1,1]:
                    self.oval((s*103,175,10),(4,7,7),EDGE)
                    self.oval((s*99,193,-22),(5,6,6),IRON)

    def torso(self):
        self.bone = 0
        f = self.fabric
        rows = [(811,190,146,0,.66),(827,204,147,0,.92),(880,193,138,0,1),
                (956,173,123,0,.65),(1003,170,119,0,.62),(1010,190,133,0,.94),
                (1036,178,126,0,.73),(1062,183,134,0,.99),(1140,198,138,0,1.03),
                (1213,211,148,1,.97),(1295,219,145,2,1.04),(1350,221,129,0,.86),
                (1387,201,109,0,1.03),(1421,107,86,0,.9),(1429,59,74,0,.65)]
        self.loft((0,0,0),rows if self.high else [rows[i] for i in [0,4,9,12,14]],
                  f,20,3,.85)
        self.oval((0,1470,0),(64,90,68),SKIN)
        self.loft((0,0,0),[(1396,107,107,0,.7),(1420,98,98,0,.96),(1463,87,90,0,.85)],COLLAR,18)
        self.loft((0,0,0),[(949,184,137,0,.6),(955,185,138,0,1),(1009,184,136,0,.9)],BOOT,18)
        self.loft((0,0,0),[(1394,103,101,0,.82),(1414,116,114,0,1),
                                 (1436,99,103,0,.68),(1451,110,109,0,1.08),
                                 (1464,98,96,0,.74),(1480,103,98,0,.98),(1491,79,81,0,.65)],
                  "645644",16,3.6)
        self.box((0,978,138),(71,47,11),EDGE)
        self.box((0,1167,-166),(315,341,136),"504c38")
        self.box((0,1293,-219),(328,103,65),"777052")
        for s in [-1,1]:
            x = 119*s
            self.box((x,1206,127),(109,131,41),f, s*.04)
            self.box((x,1237,151),(115,36,11),"777863" if not self.officer else "58604e")
            self.box((s*143,1179,126),(32,330,27),HIDE,s*-.09)
            self.box((s*158,1353,87),(31,124,27),HIDE,-s*.08,-.67)
            self.box((s*161,1384,1),(31,23,143),HIDE)
            self.box((s*116,981,135),(123,101,64),BOOT)
            if not self.high:
                continue
            self.box((s*62,1364,121),(55,125,25),COLLAR,-s*.51,.42)
            self.box((s*62,1368,137),(13,76,5),EDGE,-s*.51,.42)
            self.box((s*154,1396,15),(116,14,67),COLLAR,-s*.16)
            self.oval((s*105,1409,24),(9,5,9),GOLD)
            self.box((x,1202,151),(18,106,6),COLLAR)
            self.oval((s*106,1234,158),(7,7,4),EDGE)
            self.box((s*153,1295,144),(38,48,8),EDGE)
            self.box((s*153,1295,149),(24,35,7),HIDE)
            self.box((s*120,1171,-252),(22,307,12),HIDE)
            self.box((s*120,1171,-261),(32,33,8),EDGE)
            self.box((s*120,1171,-265),(21,23,6),HIDE)
            for j in [-1,0,1]:
                px = s*116+j*41
                self.box((px,1004,170),(38,41,10),HIDE)
                self.box((px,971,171),(13,44,8),HIDE)
                self.oval((px,967,177),(5,6,4),EDGE,6)
            self.box((s*133,881,120),(116,54,29),COLLAR,s*.16)
        if self.high:
            self.box((0,1208,142),(33,304,12),COLLAR)
            for i in range(6):
                self.oval((0,1052+60*i,151),(9,9,5),GOLD if self.officer else EDGE,7)
            self.oval((189,918,-74),(74,117,65),"6b694b")
            self.box((193,915,-82),(112,22,125),HIDE)
        else:
            self.box((189,918,-74),(132,208,110),"6b694b")
        self.box((-208,960,-51),(52,199,97),HIDE,-.24)

    def limbs(self):
        for i in range(2):
            self.bone = 2+i*2
            self.sleeve(99,424,"515749",1)
            self.bone += 1
            self.sleeve(78,232,"555944",1)
            # The shaft overlaps the ankle. The lower and upper boot can
            # rotate independently without a gap at the leather cuff.
            self.loft((0,0,0),[(-366,60,62,0,.69),(-308,67,69,0,1),
                               (-255,71,70,0,.83),(-169,78,76,0,1)] if self.high else
                      [(-366,60,62,0,.69),(-284,70,68,0,.91),(-169,78,76,0,1)],BOOT,14,1,.78)
            if self.high:
                for y in [-265,-228,-191]:
                    self.box((0,y,0),(142,15,144),"49392d")
            self.bone = 11+i
            self.loft((0,0,0),[(2,72,111,51,.49),(23,76,116,56,.88),
                              (59,72,114,52,.97),(106,63,79,7,.84)],BOOT,14,0,.78)
            if self.high:
                self.box((0,12,56),(143,24,238),IRON)
                for y in [64,78,92]:
                    self.box((0,y,148-(y-64)*1.85),(81,6,12),"352923")
            self.bone = 6+i*2
            self.sleeve(84,310,self.fabric,1)
            self.bone += 1
            self.sleeve(67,281,self.fabric,.75)
            if self.high:
                self.box((0,-248,0),(103,33,105),COLLAR)

    def sleeve(self, radius, length, color, taper):
        rows = [(-length-24,.29,.6),(-length,.69,.81),(-length+35,.82,1),
                (-length+50,.68,.62),(-length+75,.89,1),(-length+91,.78,.85),
                (-length*.44,.93,.93),(-44,1,1),(4,.99,1),(47,.78,.95),(68,.19,1)]
        chosen = rows if self.high else [rows[i] for i in [0,2,7,10]]
        self.loft((0,0,0),[(y,r*radius,r*radius*taper,0,v) for y,r,v in chosen],
                  color,12,2 if self.high else 0)

    def weapon(self):
        self.bone = 10
        self.box((0,3,73),(48,98,145),"5b3926",0,-.06)
        self.box((0,4,183),(44,70,96),"643c26",0,-.18)
        self.box((0,21,246),(38,54,90),"734832",0,-.19)
        self.box((0,17,520),(48,48,560),"75492f")
        self.box((0,47,686),(22,22,735),IRON)
        self.box((0,21,370),(54,68,161),METAL)
        if self.high:
            self.box((0,0,8),(51,104,14),IRON)
            self.box((0,51,85),(41,9,119),"7e4b31")
            self.box((0,52,392),(41,27,154),"585853")
            self.box((0,-10,285),(32,31,6),IRON)
            self.box((0,-35,310),(14,9,54),IRON)
            self.box((0,73,461),(24,35,70),METAL)
            self.box((0,73,1006),(10,30,15),IRON)
            for z in [461,652,783]:
                self.box((0,31,z),(54,71,21),IRON)
            self.box((0,-25,364),(34,48,72),IRON)
            self.oval((36,37,316),(13,13,14),METAL)
        for z in [261,538]:
            self.oval((0,-12,z),(45,50,64),HIDE)
            if self.high:
                for i in range(4):
                    self.oval((32,0,z-33+20*i),(15,31,11),"634630",6)
                self.oval((-22,25,z-8),(18,17,43),HIDE)

    def generate(self):
        self.torso()
        self.face()
        self.limbs()
        self.weapon()
        return self.points, self.indices


class Courier(Mesh):
    """Civilian field jacket, wool scarf, beret, canvas dispatch bag."""
    def __init__(self, detailed):
        super().__init__(detailed, False)
        self.fabric = "355576"
        self.courier = True

    def beret(self):
        def tilt(p, a):
            p[1:,:,0] -= 27
            p[1:,:,1] += 21*np.sin(a)
        self.loft((0,0,0),[(157,82,99,0,.63),(174,88,108,0,1)],"382921",22)
        self.loft((0,0,0),[(167,85,104,0,.7),(183,110,116,4,.9),
                           (207,115,124,10,1),(227,83,93,9,1.1),(236,1,1,5,1)],
                  "212c40",26,1.5,1.,tilt)
        self.oval((-26,237,3),(6,7,5),"141a24",8)

    def torso(self):
        self.bone = 0
        self.loft((0,0,0),[(817,177,124,0,.67),(854,196,139,0,.94),
                  (932,181,138,0,1),(977,173,124,1,.57),(1030,180,133,0,1.03),
                  (1170,195,137,0,1),(1250,212,148,0,1),(1334,220,137,0,.86),
                  (1390,190,101,0,.94),(1425,90,81,0,.7),(1495,60,58,12,.7)],
                  self.fabric,24,3.4,.77)
        for side in (-1,1):
            self.box((side*107,1172,125),(102,118,29),"304762",side*.05)
            self.box((side*107,1223,144),(109,33,10),"4d6681",side*.05)
            if self.high:
                self.oval((side*107,1214,150),(6,6,4),GOLD,7)
                self.box((side*116,1348,103),(66,128,27),"426185",-.53*side)
        self.box((0,1196,151),(17,379,12),"28364e")
        for i in range(6):
            self.oval((0,1049+58*i,159),(7,7,5),GOLD,7)
        self.loft((0,0,0),[(1369,113,122,12,.52),(1391,136,140,15,.95),
                  (1432,116,133,18,1.05),(1450,124,121,17,.68),(1482,92,108,21,1)],
                  "a64231",20,3.)
        for i in range(2):
            self.box((64+29*i,1332,144+i*13),(49,182-42*i,28),"ab4331",.17+.23*i)
        # A continuous sling and a weathered document case at the hip.
        for side in (-1,1):
            self.box((0,1183,side*164),(38,552,17),"77472d",.63)
        self.box((167,946,110),(156,183,143),"8f6941",-.12)
        self.box((167,982,183),(162,83,19),"bd9053",-.12)
        self.box((165,951,194),(20,85,9),HIDE,-.12)
        self.box((165,938,201),(31,20,9),GOLD,-.12)
        self.box((-146,1397,0),(38,36,321),"764325")

    def weapon(self):
        # The unarmed courier has hands bound to the two forearms.
        for i in range(2):
            self.bone = 7+2*i
            self.oval((0,-314,0),(37,65,32),HIDE,10)
            if self.high:
                self.oval(((1-2*i)*29,-301,14),(13,32,13),HIDE,7)


if __name__ == "__main__":
    path = Path("build")
    path.mkdir(exist_ok=True)
    pattern(path)
    for kind in ["officer","guard","courier"]:
        for lod in ["near","far"]:
            obj = Courier(lod=="near") if kind=="courier" else Mesh(lod=="near",kind=="officer")
            result = obj.generate()
            (path / f"{kind}_{lod}.json").write_text(json.dumps(result))
            print(kind, lod, len(obj.points), "vertices", len(obj.indices)//3, "triangles")
