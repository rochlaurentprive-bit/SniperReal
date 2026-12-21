"""Original six-wheel field transport, in metres. Run before pack_lorry.gd.

Each detail level is a single indexed surface. UV2 carries the finish number
and ambient exposure. The cabin faces +Z, the axle line runs along X.
"""
import json
from math import cos, pi, sin, tau
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates

X,Y,Z = np.eye(3)
V = np.array
# Colour and finish. The regional paint and weather shader uses the same IDs.
COAT=("838877",1)
RIM=("9fa18c",1)
DULL=("626957",1)
TARP=("958a6c",2)
SEAM=("6e664e",2)
GLASS=("304044",3)
MIRROR=("45575c",9)
BULB=("eddca7",4)
TIRE=("333134",5)
BLACK=("191d1d",0)
STEEL=("727574",6)
IRON=("373934",6)
WOOD=("7f6849",7)
OAK=("695239",7)
WHITE=("e0d9b7",0)
RED=("ab3c27",8)
BELT=("584430",0)


def unit(v):
    return v / np.linalg.norm(v)


class Truck:
    def __init__(self, level):
        self.near = level == "near"
        self.middle = level == "middle"
        self.vertices = []
        self.indices = []
        self.lookup = {}

    def face(self, pts, mat, outward, normals=None):
        pts = np.asarray(pts, dtype=float)
        n = unit(np.cross(pts[1]-pts[0],pts[2]-pts[0]))
        flip = np.dot(n,outward) > 0
        if not flip:
            n = -n
        ids = []
        for i,p in enumerate(pts):
            v = np.concatenate([p,n if normals is None else normals[i]]).round(6)
            key = (*v, *mat)
            if key not in self.lookup:
                self.lookup[key] = len(self.vertices)
                self.vertices.append([*map(float,v), mat[0], mat[1]])
            ids.append(self.lookup[key])
        for i in range(1,len(ids)-1):
            self.indices.extend([ids[0],ids[i+1],ids[i]] if flip else [ids[0],ids[i],ids[i+1]])

    def box(self,c,size,mat,axes=(X,Y,Z)):
        c=V(c)
        half=np.asarray(axes)*np.asarray(size)[:,None]/2
        for j,d in enumerate(half):
            a,b=half[(j+1)%3],half[(j+2)%3]
            for s in [-1,1]:
                p=c+s*d
                self.face([p-a-b,p+a-b,p+a+b,p-a+b],mat,d*s)

    def bar(self,a,b,width,mat,depth=None):
        a,b=V(a),V(b)
        z=unit(b-a)
        x=unit(np.cross(z,Y if abs(z[1])<.98 else Z))
        self.box((a+b)/2,(width,depth or width,np.linalg.norm(b-a)),mat,(x,np.cross(z,x),z))

    def lathe(self,c,axis,profile,mat,n=16,caps=True):
        """Section points are (axial displacement, radius), including return lips."""
        c=V(c)
        a=unit(np.cross(axis,Y if abs(axis[1])<.98 else Z))
        b=np.cross(axis,a)
        spokes=[a*cos(i*tau/n)+b*sin(i*tau/n) for i in range(n)]
        rings=[[c+axis*x+v*r for v in spokes] for x,r in profile]
        for j,(lo,hi) in enumerate(zip(rings,rings[1:])):
            (x,r),(y,s)=profile[j:j+2]
            normals=[unit(v*(y-x)+axis*(r-s)) for v in spokes]
            for i in range(n):
                m,k=normals[i-1],normals[i]
                self.face([lo[i-1],lo[i],hi[i],hi[i-1]],mat,m+k,[m,k,k,m])
        if caps:
            self.face(rings[0],mat,-axis)
            self.face(rings[-1],mat,axis)

    def hull(self,sections,mat,axis=Y):
        # Chamfered corners and tapered roof/bonnet panels.
        rings=[]
        for level,half,low,high,r in sections:
            points=[(-half+r,low),(half-r,low),(half,low+r),(half,high-r),
                    (half-r,high),(-half+r,high),(-half,high-r),(-half,low+r)]
            rings.append([X*x+level*axis+(Z if axis is Y else Y)*z for x,z in points])
        self.face(rings[0],mat,-axis)
        self.face(rings[-1],mat,axis)
        for lo,hi in zip(rings,rings[1:]):
            center=np.mean(lo+hi,axis=0)
            for i in range(8):
                pts=[lo[i-1],lo[i],hi[i],hi[i-1]]
                self.face(pts,mat,np.mean(pts,axis=0)-center)

    def wheel(self,s,z):
        c=V([s*.992,.526,z])
        a=s*X
        if self.middle:
            self.lathe(c,a,[(-.171,.445),(-.12,.53),(.12,.53),(.176,.438)],TIRE,14)
            self.lathe(c,a,[(.176,.295),(.188,.247),(.202,.13)],COAT,12)
            self.lathe(c,a,[(.20,.104),(.24,.075)],DULL,8)
            return
        if not self.near:
            self.lathe(c,a,[(-.18,.53),(.17,.53)],TIRE,10)
            self.lathe(c,a,[(.17,.294),(.19,.258)],DULL,8)
            return
        self.lathe(c,a,[(-.168,.29),(-.17,.449),(-.124,.51),(.12,.51),(.173,.446),
                        (.182,.36),(.159,.279)],TIRE,20,False)
        for i in range(28):
            u=i*tau/28
            r=Y*cos(u)+Z*sin(u)
            tang=unit(np.cross(X,r))
            self.box(c+.512*r,(.267,.037,.079),TIRE,(X,r,tang))
        self.lathe(c,a,[(.112,.291),(.17,.297),(.183,.278),(.148,.247),(.145,.196),
                        (.199,.145)],COAT,16)
        self.lathe(c,a,[(.195,.102),(.243,.093),(.252,.074)],DULL,10)
        for i in range(8):
            u=tau*i/8
            r=Y*cos(u)+Z*sin(u)
            self.lathe(c+.224*r,a,[(.149,.034),(.154,.032)],BLACK,6)
            self.lathe(c+.129*r,a,[(.198,.018),(.223,.015)],STEEL,6)

    def running_gear(self):
        box=self.box
        box((0,.84,-.06),(1.34,.237,5.92),IRON)
        for z in [-2.38,-1.155,2.10]:
            if self.near:
                self.lathe((0,.538,z),X,[(-.88,.09),(.88,.09)],IRON,8)
                self.lathe((0,.538,z),X,[(-.23,.126),(-.1,.196),(.1,.196),(.23,.126)],BLACK,10)
            for s in [-1,1]:
                self.wheel(s,z)
        for s in [-1,1]:
            box((s*.946,.639,.42),(.46,.085,1.1),DULL)
            box((s*.787,.88,.41),(.22,.38,1.),IRON)
            if self.near:
                for i in range(4):
                    box((s*(.961+i*.052),.688,.419),(.021,.014,1.),STEEL)
                box((s*1.03,.482,-3.),(.474,.54,.044),TIRE)
                box((s*.88,.648,-.39),(.391,.535,.49),COAT)
                for z in [-.55,-.235]:
                    box((s*.89,.629,z),(.405,.533,.046),IRON)
                box((s*.95,.43,1.42),(.45,.52,.036),BLACK)
            # Curved mudguards wrap around the front axle.
            count=14 if self.near else (8 if self.middle else 4)
            for i in range(count):
                u=(i+.5)*2.88/count-1.44
                r=Y*cos(u)+Z*sin(u)
                p=V([s*.898,.532,2.1])
                self.box(p+.688*r,(.642,.068,1.99*.72*np.tan(1.44/count)),COAT,(X,r,np.cross(X,r)))
                if self.near:
                    self.box(p+s*.308*X+.658*r,(.036,.108,1.46*np.tan(1.44/count)),DULL,(X,r,np.cross(X,r)))

    def cabin(self):
        box=self.box
        self.hull([(.916,.944,.118,1.63,.098),(1.785,1.028,.126,1.61,.074),
                   (2.536,.956,.16,1.383,.116)],COAT)
        self.hull([(2.531,1.022,.068,1.49,.11),(2.621,1.02,.075,1.481,.12),
                   (2.69,.907,.159,1.37,.102)],RIM)
        # Slightly raked, split windscreen. The upper edge sits under the roof lip.
        a,b=V([0,1.892,1.604]),V([0,2.488,1.429])
        for s in [-1,1]:
            x=s*X
            for pad,mat,offset in [(.0,BLACK,.01),(.039,GLASS,.022)]:
                lo=a+X*s*(.028+pad)+Y*pad+Z*(offset-.29*pad)
                hi=b+X*s*(.028+pad)-Y*pad+Z*(offset+.29*pad)
                u=x*(.795-pad*2)
                self.face([lo,lo+u,hi+u,hi],mat,Z)
                def door(y,z):
                    return x*(1.031-(y-1.785)*.096+offset)+Y*y+Z*z
                self.face([door(1.846+pad,.322+pad),door(1.846+pad,1.399-pad),
                           door(2.47-pad,1.218-pad),door(2.47-pad,.322+pad)],mat,x)
            if self.middle:
                box((s*1.046,1.411,.817),(.042,.776,1.079),DULL)
                self.bar((s*1.026,1.819,1.353),(s*1.325,2.177,1.48),.032,IRON)
                self.lathe((s*1.327,2.232,1.48),Z,[(-.025,.119),(.034,.111)],DULL,8)
                self.bar(a+x*.18+Z*.052,b+x*.426+Z*.044,.022,IRON)
            if not self.near:
                continue
            self.bar(a+x*.18+Z*.052,b+x*.426+Z*.044,.018,IRON)
            self.bar(a+x*.074+Z*.047,a+x*.53+Z*.048,.022,BLACK)
            self.bar((s*1.01,1.866,1.15),(s*.946,2.48,1.15),.029,DULL)
            # Recessed seam, raised stamped door panel and handle.
            box((s*1.035,1.408,.817),(.018,.799,1.096),IRON)
            box((s*1.047,1.408,.817),(.022,.764,1.065),COAT)
            box((s*1.081,1.662,.467),(.039,.034,.174),STEEL)
            for y in [1.16,1.688]:
                box((s*1.066,y,1.362),(.045,.147,.046),DULL)
            self.bar((s*1.026,1.819,1.353),(s*1.325,2.177,1.48),.024,IRON)
            self.bar((s*1.028,1.958,1.325),(s*1.325,2.177,1.48),.018,IRON)
            self.lathe((s*1.327,2.232,1.48),Z,[(-.025,.116),(.022,.116),(.039,.093)],DULL,12)
            self.lathe((s*1.327,2.232,1.48),Z,[(-.032,.099),(-.025,.099)],MIRROR,12)
            # Painted split diamond and convoy number on the doors.
            center=V([s*1.061,1.373,.815])
            for j in [-1,1]:
                for k in [-1,1]:
                    self.bar(center+Y*j*.249+Z*k*.025,center+Z*k*.249+Y*j*.025,.013,WHITE)
            self.digits(center+s*X*.004,-s*Z,Y,'24',.148)

    def digits(self,c,x,y,text,height):
        segments=[(-.28,.5,.28,.5),(.28,.5,.28,0),(.28,0,.28,-.5),(.28,-.5,-.28,-.5),
                  (-.28,0,-.28,-.5),(-.28,.5,-.28,0),(-.28,0,.28,0)]
        for i,d in enumerate(text):
            origin=c+(i-(len(text)-1)/2)*height*.86*x
            for k in {'1':'12','2':'01643','4':'5612','6':'056234','7':'012','-':'6'}[d]:
                u,v,w,h=segments[int(k)]
                self.bar(origin+(x*u+y*v)*height,origin+(x*w+y*h)*height,height*.122,WHITE,height*.115)

    def bonnet(self):
        box=self.box
        self.hull([(1.37,.74,.94,1.831,.113),(2.93,.589,.932,1.713,.078),
                   (3.04,.53,.936,1.676,.061)],COAT,Z)
        box((0,1.32,3.057),(.938,.689,.059),BLACK)
        for i in range(-8,9) if self.near else range(-4,5):
            box((i*(.054 if self.near else .1),1.314,3.098),(.021,.657,.037),DULL)
        box((0,.725,3.176),(2.34,.203,.174),DULL)
        if self.near:
            box((0,1.67,3.075),(.938,.042,.066),RIM)
            for y in [1.14,1.46]:
                box((0,y,3.091),(.935,.021,.012),IRON)
            box((0,1.56,3.129),(.233,.069,.016),STEEL)
            self.bar((0,1.843,1.593),(0,1.715,2.974),.021,RIM)
            self.lathe((0,1.701,2.849),Y,[(0,.048),(.059,.048),(.064,.062),(.079,.056)],STEEL,10)
            box((0,.727,3.275),(.566,.161,.04),BLACK)
            self.digits(V([0,.727,3.298]),X,Y,'67-214',.106)
        for s in [-1,1]:
            p=V([s*.866,1.299,2.827])
            n=16 if self.near else 7
            self.lathe(p,Z,[(-.192,.08),(-.083,.164),(.071,.165)],DULL,n)
            self.lathe(p,Z,[(.071,.142),(.093,.131)],BULB,n)
            if self.middle:
                box(p+Y*.054+Z*.107,(.289,.09,.021),DULL)
                self.bar((s*.48,1.252,2.787),(s*1.06,1.252,2.787),.062,IRON)
                for j in range(8):
                    z=1.878+.087*j
                    box((s*(.759-(z-1.37)*.097),1.471,z),(.039,.244,.042),IRON)
            if not self.near:
                continue
            self.lathe(p,Z,[(.061,.17),(.092,.171),(.098,.145)],STEEL,n,False)
            box(p+Y*.054+Z*.107,(.289,.09,.021),DULL)
            self.bar((s*.48,1.252,2.787),(s*1.06,1.252,2.787),.062,IRON)
            self.bar((s*.824,.791,3.072),(s*.824,1.211,2.833),.047,IRON)
            box((s*.467,1.327,3.096),(.033,.716,.048),RIM)
            box((s*.88,.731,3.244),(.158,.227,.073),IRON)
            for j in range(11):
                z=1.858+.069*j
                x=.74-(z-1.37)*.097
                box((s*(x+.009),1.471,z),(.039,.287,.032),DULL)
                box((s*(x+.017),1.466,z+.012),(.027,.244,.016),BLACK)
            self.bar((s*.739,1.297,1.648),(s*.61,1.298,2.872),.024,RIM)
            self.bar((s*.741,1.144,1.783),(s*.72,1.47,1.783),.041,IRON)

    def cargo(self):
        box=self.box
        box((0,1.117,-1.621),(2.347,.119,3.432),DULL)
        for s in [-1,1]:
            planks=1 if not (self.near or self.middle) else 4
            for j in range(planks):
                y=1.179+(j+.5)*.61/planks
                box((s*1.086,y,-1.622),(.096,.604/planks,3.383),WOOD if j%2==0 else OAK)
                box((0,y,-1.622+s*1.66),(2.134,.604/planks,.075),OAK if j%2==0 else WOOD)
            if self.middle:
                for i in range(5):
                    box((s*1.16,1.445,-3.245+i*.816),(.073,.728,.086),DULL)
                box((s*.942,1.46,-3.348),(.094,.721,.069),DULL)
                box((s*.96,1.004,-3.289),(.139,.109,.077),RED)
            if self.near:
                for i in range(5):
                    z=-3.245+i*.816
                    box((s*1.16,1.445,z),(.073,.728,.086),DULL)
                    for y in [1.19,1.622]:
                        self.lathe((s*1.197,y,z),s*X,[(0,.023),(.012,.019)],STEEL,6)
                box((s*.942,1.46,-3.348),(.094,.721,.069),DULL)
                box((s*.779,1.227,-3.362),(.083,.243,.031),IRON)
                self.lathe((s*.773,1.162,-3.392),X,[(-.11,.037),(.11,.037)],STEEL,8)
                box((s*.991,.988,-3.222),(.237,.16,.083),IRON)
                self.lathe((s*.991,.988,-3.264),-Z,[(0,.065),(.023,.059)],RED,10)
                self.bar((s*.966,1.7,-3.381),(s*.585,1.7,-3.371),.032,DULL)
        if self.near:
            box((0,1.415,-3.352),(.599,.162,.029),IRON)
            self.digits(V([0,1.414,-3.37]),-X,Y,'67-214',.108)
            self.lathe((-.661,.551,-3.112),Z,[(-.28,.056),(.34,.056)],IRON,10)
            self.lathe((-.661,.551,-3.397),-Z,[(0,.045),(.002,.044)],BLACK,10)
        # The skin sags between the five hoops. Near the hem diagonal
        # wrinkles converge towards the five anchor points on either side.
        def arch(t,q):
            z=-3.318+3.36*t
            belly=sin(4*pi*t)**2
            if abs(q)<=1:
                u=q*1.32
                return V([1.165*sin(u),2.523+.51*cos(u)-.062*belly+.009*cos(9*q),z])
            h=abs(q)-1.
            crease=sin(29*t+4*h)+.57*sin(45*t-3*h)+.37*cos(71*t+h*5)
            w=1.128+.023*belly+.018*crease*h+.06*h
            return V([w*np.sign(q),2.657-1.016*h-.042*belly,z])
        seg=36 if self.near else (12 if self.middle else 4)
        profile=np.linspace(-2,2,33 if self.near else (17 if self.middle else 9))
        for i in range(seg):
            for j in range(len(profile)-1):
                a,b=profile[j:j+2]
                pts=[arch(i/seg,a),arch(i/seg,b),arch((i+1)/seg,b),arch((i+1)/seg,a)]
                outward=V([a+b,1 if abs(a+b)<2 else 0,0])
                self.face(pts,TARP,outward)
        for t in [0,1]:
            for a,b in zip(profile,profile[1:]):
                self.face([arch(t,a),arch(t,b),V([0,1.662,3.36*t-3.318])],SEAM,Z*(t*2-1))
        if self.middle:
            for t in [.0,.25,.5,.75,1.]:
                for s in [-1,1]:
                    self.bar(arch(t,s),arch(t,2*s),.043,SEAM)
        if not self.near:
            return
        for i in range(5):
            t=i/4
            for j in range(0,32,2):
                a,b=profile[j],profile[j+2]
                self.bar(arch(t,a),arch(t,b),.034,SEAM)
            for s in [-1,1]:
                p=arch(t,s*2)
                self.bar(p,[s*1.201,1.355,-3.245+i*.816],.036,BELT)
                for y in [1.392,1.611]:
                    box((s*1.212,y,p[2]),(.033,.031,.064),STEEL)
        for s in [-1,1]:
            for i in range(seg):
                self.bar(arch(i/seg,2*s),arch((i+1)/seg,2*s),.028,SEAM)
            self.bar([s*.96,1.82,-3.366],[s*.96,2.759,-3.345],.035,BELT)
            for i in range(7):
                self.lathe((s*.973,1.866+i*.137,-3.367),-Z,[(0,.02),(.012,.016)],RIM,6)
        self.lathe((0,1.835,-3.36),X,[(-1.097,.083),(1.097,.083)],TARP,10)

    def bake(self):
        self.running_gear()
        self.cabin()
        self.bonnet()
        self.cargo()
        # Sample the amount of surrounding geometry along the normal. This
        # darkens recesses behind the grille and under the wheel arches.
        pts=np.asarray([v[:3] for v in self.vertices])
        normals=np.asarray([v[3:6] for v in self.vertices])
        grid=np.zeros((100,100,200),np.float32)
        cells=(pts+[2, .48, 4])*25
        for i in range(6):
            for j in range(6-i):
                q=np.array([i,j,5-i-j])/5
                vox=np.einsum("k,nkj->nj",q,cells[np.asarray(self.indices).reshape(-1,3)]).astype(int)
                grid[tuple(vox.T)]=1.
        ambient=gaussian_filter(grid,2.9)
        density=map_coordinates(ambient,(cells+2.9*normals).T,order=1)
        for v,occ in zip(self.vertices,density):
            v.append(round(float(np.clip(1.04-2.32*occ,.55,1)),4))
        return [self.vertices,self.indices]


def grain():
    rng=np.random.default_rng(704)
    layer=np.zeros((512,512))
    for sigma in [45,18,6,2,.8,.1]:
        a=gaussian_filter(rng.standard_normal(layer.shape),sigma,mode="wrap")
        layer+=a/a.std()
    scuffs=rng.standard_normal(layer.shape)
    streak=gaussian_filter(scuffs,(21,1),mode="wrap")
    surface=np.stack([layer/layer.std(),scuffs,streak/streak.std()],axis=-1)
    np.clip(128+surface*43,0,255).astype('uint8').tofile('build/coachwork.rgb')


if __name__=='__main__':
    Path("build").mkdir(exist_ok=True)
    grain()
    for name in ["near","middle","far"]:
        v,i=Truck(name).bake()
        assert np.isfinite(V([p[:6] for p in v])).all()
        print(name,len(v),"vertices",len(i)//3,"triangles")
        Path("build/lorry_"+name+".json").write_text(json.dumps([v,i],separators=(',',':')))
