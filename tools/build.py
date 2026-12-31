"""In This Town | editable harbor kit. Run with Blender --background --factory-startup --python build.py"""
import bpy, math, random, pathlib, bmesh
from mathutils import Vector, Euler
from math import sin,cos,pi,tau
bpy.ops.wm.read_factory_settings(use_empty=True)
out=pathlib.Path(__file__).resolve().parent
dest=out.parent/'harbor_kit'
dest.mkdir(exist_ok=True)
random.seed(17)
rand=random.uniform
ink='222634'; brass='b38249'; white='f9ead0'; red='bb3622'; timber='663824'
mats={}
def material(c):
 if c not in mats:
  m=bpy.data.materials.new(c)
  m.use_nodes=True
  rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
  m.diffuse_color=rgb
  shader=m.node_tree.nodes.get('Principled BSDF')
  shader.inputs['Base Color'].default_value=rgb
  shader.inputs['Roughness'].default_value=.7 if c!=brass else .36
  if c in ['ffdb8c','ff9925']:
   shader.inputs['Emission Color'].default_value=rgb
   shader.inputs['Emission Strength'].default_value=3.
  mats[c]=m
 return mats[c]
verts=[]; faces=[]; ids=[]; kit=[]
def geo(v,f,c):
 start=len(verts);verts.extend(v)
 faces.extend([tuple(start+i for i in face) for face in f]);ids.extend([c]*len(f))
def box(p,size,c,rot=(0,0,0)):
 mat=Euler(rot).to_matrix()
 geo([Vector(p)+mat@Vector((x*size[0]/2,y*size[1]/2,z*size[2]/2)) for z in [-1,1] for y in [-1,1] for x in [-1,1]],[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(1,3,7,5),(0,4,6,2)],c)
def sweep(points,rs,c,n=9):
 pts=list(map(Vector,points));v=[];f=[]
 for j,p in enumerate(pts):
  d=(pts[min(j+1,len(pts)-1)]-pts[max(0,j-1)]).normalized()
  u=d.orthogonal().normalized() if j==0 else (u-d*u.dot(d)).normalized()
  w=d.cross(u)
  for i in range(n):
   a=tau*i/n
   v.append(p+(u*cos(a)+w*sin(a))*rs[j])
   if j:
    k=j*n+i;l=j*n+(i+1)%n
    f.append((k-n,l-n,l,k))
 f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
 geo(v,f,c)
def rod(a,b,r,c,n=9):sweep([a,b],[r,r],c,n)
def lathe(x,y,profile,c,n=20):sweep([(x,y,z) for z,r in profile],[r for z,r in profile],c,n)
def orb(p,sz,c,n=10):
 v=[];f=[]
 for j in range(6):
  h=(j/5-.5)*3.13
  for i in range(n):
   a=tau*i/n
   v.append(Vector(p)+Vector((cos(a)*cos(h)*sz[0],sin(a)*cos(h)*sz[1],sin(h)*sz[2])))
   if j:
    k=j*n+i;l=j*n+(i+1)%n
    f.append((k-n,l-n,l,k))
 geo(v,f,c)
def finish(name,bevel=0,smooth=False):
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(verts,[],faces);mesh.update()
 colors=list(dict.fromkeys(ids))
 for c in colors:mesh.materials.append(material(c))
 for poly,c in zip(mesh.polygons,ids):
  poly.material_index=colors.index(c);poly.use_smooth=smooth
 obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
 if bevel:
  mod=obj.modifiers.new('Eased edges','BEVEL');mod.width=bevel;mod.segments=2;mod.limit_method='ANGLE'
  obj.modifiers.new('Face normals','WEIGHTED_NORMAL')
 kit.append(obj);verts.clear();faces.clear();ids.clear()
def leaf(p,a,size,c):
 axis=Vector((cos(a),sin(a),rand(-.7,.8)))*size
 side=Vector((-sin(a),cos(a),0))*size*.42
 q=Vector(p)
 v=[q,q+axis*.48+side,q+axis,q+axis*.48-side,q+axis*.49+Vector((0,0,size*.19))]
 f=[(i,(i+1)%4,4) for i in range(4)]
 geo(v,f+[tuple(reversed(k)) for k in f],c)
# Wind-shaped broadleaf crown and branching trunk
sweep([(0,0,0),(-.13,0,.7),(.13,0,2.8),(0,.2,4.6),(-.5,.1,6.9)],[.46,.32,.25,.17,.045],timber)
for j in range(15):
 a=j*2.4
 direction=Vector((cos(a),sin(a),0))
 start=Vector((0,0,2.2+j*.23))
 end=direction*rand(1.6,2.85)+start+Vector((0,0,1.98))
 sweep([start,start+direction*.85+Vector((0,0,.91)),end],[.16,.116,.048],timber)
 for k in range(8):
  q=end+Vector((rand(-1.1,1.1),rand(-1,1),rand(-.56,.65)))
  rod(end,q,.038,timber,6)
  orb(q,(.79,.74,.59),random.choice(['203b25','284724','345420']),7)
  for t in range(36):
   h=rand(-1,1);b=rand(0,tau)
   off=Vector((.77*cos(b)*math.sqrt(1-h*h),.74*sin(b)*math.sqrt(1-h*h),.59*h))
   leaf(q+off,b,rand(.24,.54),random.choice(['445e27','608032','729140','3f6b30','244728']))
finish('Elm')
# Hydrangea bed
for j in range(130):
 a=j*2.4
 leaf((rand(-.48,.48),rand(-.23,.23),rand(.18,.52)),a,rand(.15,.36),random.choice(['2a5024','315c2f','4b7737']))
for j in range(9):
 x=rand(-.53,.53);y=rand(-.2,.2);z=rand(.47,.76)
 rod((x,y,.03),(x,y,z),.018,'355a2e',5)
 for k in range(32):
  a=2.4*k;h=k/32
  p=Vector((x+.166*cos(a)*math.sqrt(1-h*h),y+.166*sin(a)*math.sqrt(1-h*h),z+.184*h))
  c=random.choice(['d6749b','fcb5c5','e693ac'] if j%3 else ['8774c9','c3a7f6','b09de3'])
  for t in range(4):leaf(p,t*pi/2+a,.049,c)
finish('Hydrangea')
# A galvanized, rolled-edge gooseneck with spun enamel reflector
arch=[(1.5*(1-cos(pi*i/18))/2,0,4.45+.81*sin(pi*i/18)) for i in range(19)]
sweep(arch,[.046]*19,ink,12)
for z in [4.34,4.53,6.68]:
 lathe(0,0,[(z,.148),(z+.09,.148)],ink)
lathe(1.5,0,[(4.29,.41),(4.32,.41),(4.39,.29),(4.46,.145),(4.52,.13),(4.57,.069)],ink,32)
lathe(1.5,0,[(4.264,.415),(4.29,.415)],brass,32)
orb((1.5,0,4.267),(.228,.228,.167),'ffdb8c',20)
lathe(0,.28,[(5.96,.207),(6.03,.245),(6.65,.245),(6.68,.26)],'647077')
for s in [-1,1]:
 for z in [7.03,7.12,7.21]:lathe(s,0,[(z,.09),(z+.045,.077)],'708376',10)
finish('Gooseneck',.006)
# Mailbox, handle and raised flag
box((0,0,.59),(.14,.14,1.18),white)
box((0,0,1.13),(.32,.69,.1),timber)
box((0,0,1.305),(.445,.645,.259),white)
for i in range(16):
 a=(i+.5)*pi/16
 box((.207*cos(a),0,1.43+.207*sin(a)),(.032,.66,.044),white,(0,-a,0))
rod((0,-.325,1.43),(0,.325,1.43),.21,white,32)
box((0,-.342,1.568),(.133,.054,.04),ink)
box((-.247,0,1.55),(.038,.046,.44),red)
box((-.247,.08,1.72),(.04,.18,.121),red)
rod((-.28,0,1.34),(-.22,0,1.34),.061,brass)
finish('Postbox',.009)
# Picket fence
for i in range(13):
 x=(i-6)*.25
 box((x,0,.51),(.164,.067,.97),white)
 orb((x,0,.988),(.082,.034,.09),white)
for x in (-1.59,1.59):
 box((x,0,.56),(.145,.145,1.12),white)
 box((x,0,1.117),(.192,.192,.079),white)
 orb((x,0,1.217),(.094,.094,.094),white)
for z in [.26,.787]: box((0,.053,z),(3.16,.07,.09),white)
finish('Pickets',.009)
# Antique brass and enamel wall lantern
box((0,.04,0),(.19,.08,.47),ink)
rod((0,0,.26),(0,-.26,.26),.032,brass)
for z in (-.24,.22):
 lathe(0,-.24,[(z,.245),(z+.05,.22),(z+.11,.084)],ink,6)
lathe(0,-.24,[(-.185,.156),(.198,.187)],'ffdb8c',6)
for j in range(6):
 a=tau*j/6
 rod((.169*cos(a),-.24+.169*sin(a),-.22),(.207*cos(a),-.24+.207*sin(a),.23),.014,ink)
finish('Lantern',.004)

# Curved scalloped cloth awning, including cream piping
for j in range(18):
 x=-4.25+j*.5
 c=red if j%2==0 else white
 v=[];f=[]
 for i in range(10):
  t=i/9; y=-.15-1.71*t; z=3.44-.64*t*t
  for side in [-1,1]:v.append((x+.25*side,y,z))
  if i:f.append((i*2-2,i*2,i*2+1,i*2-1))
 geo(v,f+[tuple(reversed(q)) for q in f],c)
 hem=[(x-.25*cos(pi*i/16),-1.86,2.58-.201*sin(pi*i/16)) for i in range(17)]
 v=[(x-.25,-1.86,2.81)]+hem+[(x+.25,-1.86,2.81)]
 geo(v,[tuple(range(len(v))),tuple(reversed(range(len(v))))],c)
 sweep(hem,[.011]*17,'f0b879',6)
 for i in range(9):
  a=i/9; b=(i+1)/9
  rod((x+.247,-.15-1.71*a,3.44-.64*a*a),(x+.247,-.15-1.71*b,3.44-.64*b*b),.009,'ecd5a6',6)
finish('StripedCanvas')
# Bellkeeper: separate rigid components, local pivots at the neck and joints
for j in range(36):
 a=j*2.4
 sweep([(1.35*cos(a),.8*sin(a),-5),(1.06*cos(a),1.32*sin(a),-2.97),(3.35*cos(a),1.76*sin(a),-.44),(3.07*cos(a),1.33*sin(a),.43),(.65*cos(a),.8*sin(a),1.21)],[.07,.16,.22,.25,.13],random.choice(['202932','293334','342d29']),7)
for s in [-1,1]:
 for j in range(74):
  rad=rand(.11,.47)
  orb((s*rand(2.42,4.44),rand(-.91,.91),rand(-.34,.67)),(rad,rad,rad),random.choice(['48423d','2d3537','716754']),6)
 for j in range(9):
  x=s*rand(2,4.5)
  sweep([(x,0,0),(x+.18,-.37,-1.5),(x-.24,-.28,rand(-4.3,-2))],[.095,.07,.01],'2f382b',6)
finish('Ribs',smooth=True)
lathe(0,0,[(-1.45,2.55),(-1.19,2.56),(-.92,2.29),(-.68,2.17),(1.55,1.82),(2.16,1.58),(2.55,1.01),(2.71,.47)],'514032',36)
for z,r in [(-1.33,2.61),(-.77,2.28),(.13,2.16),(1.63,1.89),(2.62,.89)]:
 lathe(0,0,[(z,r),(z+.105,r)],brass,36)
for i in range(24):
 a=i*tau/24
 orb((2.216*cos(a),2.216*sin(a),-.52),(.094,.094,.094),brass,7)
for i in range(23):
 a=(i-11)*.046
 box((2.072*sin(a),-2.072*cos(a),.41),(.115,.096,.235),'ff9925',(0,0,a))
sweep([(.55*cos(pi*i/16),0,2.71+.64*sin(pi*i/16)) for i in range(17)],[.133]*17,brass)
for j in range(19):
 a=rand(0,tau)
 x=2.3*cos(a);y=2.3*sin(a)
 sweep([(x,y,-1.36),(x-.14,y,-1.88),(x+.2,y,-rand(2.1,3.86))],[.078,.112,.011],'323b2b',6)
finish('Bell',smooth=True)
for name,length in [('Arm',5.3),('Forearm',5.8),('Shin',10.2)]:
 for i in range(12):
  a=tau*i/12
  r=.97 if name=='Shin' else .61
  sweep([(cos(a)*r,sin(a)*r,0),(.65*r*cos(a+.34),.71*r*sin(a+.34),-.32*length),(r*.39*cos(a),r*.44*sin(a),-.75*length),(.58*r*cos(a),.53*r*sin(a),-length)],[.21,.22,.11,.15],'292b2c' if i%2 else '3a3732',6)
 orb((0,0,0),(r*1.19,r*1.19,r*1.29),'303335')
 finish(name,smooth=True)
orb((0,0,-.32),(.85,.47,.91),'343538')
for i in range(5):
 x=(i-2)*.36
 sweep([(x,0,-.47),(1.74*x,-.16,-1.43),(x*2.36,-.49,-2.4),(x*2.19,-1.1,-3.42+abs(x))],[.21,.172,.13,.038],'373431')
finish('Hand',smooth=True)
# Headland, tilted basalt columns and foam shelf
for i in range(249):
 a=i*2.4; k=math.sqrt(i/249)
 x=18*k*cos(a);y=12*k*sin(a)
 h=8.8-7.6*k*k+rand(-1.2,.8)
 rad=rand(1.17,2.54)
 sweep([(x*1.3,y*1.24,-2),(x*1.1,y*1.13,h*.56),(x,y,h),(x-.24,y,h+.32)],[rad*1.32,rad*1.18,rad,rad*.67],random.choice(['3d4753','3c434d','57606a','444b52','555353']),6)
 if k<.64: orb((x,y,h+.3),(rad,rad,.57),'39452c',7)
finish('Basalt')
for i in range(4):
 r=3.2-.47*i
 lathe(0,0,[(i*4,r),(i*4+4,r-.47)],white if i%2==0 else red,32)
 for side in [-1,1]:
  box((side*.49,-r+.21,i*4+2),(.48,.29,1.02),ink)
  box((side*.49,-r+.047,i*4+2),(.28,.11,.74),'ffdb8c')
lathe(0,0,[(15.38,1.46),(16,2.72),(16.27,2.72)],ink,32)
lathe(0,0,[(16.27,1.42),(18.94,1.42)],'ffdb8c',32)
lathe(0,0,[(18.94,2.27),(19.22,2.39),(20.37,.41),(21.8,.055)],ink,32)
for i in range(20):
 a=i*tau/20; b=a+tau/20
 rod((2.51*cos(a),2.51*sin(a),16.26),(2.51*cos(a),2.51*sin(a),17.13),.054,ink)
 rod((2.51*cos(a),2.51*sin(a),17.13),(2.51*cos(b),2.51*sin(b),17.13),.062,ink)
 if i%2==0:rod((1.55*cos(a),1.55*sin(a),16.25),(1.55*cos(a),1.55*sin(a),19.05),.133,ink)
finish('Beacon',.016)
for x in [-.78,.78]:
 for s in [-1,1]: rod((x,s*.22,0),(x,s*.17,.51),.061,ink)
 rod((x,.19,.42),(x,.37,1.1),.052,ink)
for j in range(4):
 box((0,-.23+j*.135,.49),(2.16,.124,.055),'a85e33')
 box((0,.203+j*.031,.644+j*.133),(2.16,.071,.117),'a85e33',(-.22,0,0))
finish('SeasideBench',.015)
for i,obj in enumerate(kit):
 bpy.ops.object.select_all(action='DESELECT')
 obj.select_set(True);bpy.context.view_layer.objects.active=obj
 bpy.ops.export_scene.gltf(filepath=str(dest/(obj.name+'.glb')),export_format='GLB',use_selection=True,export_apply=True,export_animations=False)
 obj.location=((i%4)*11,(i//4)*12,0)
 obj.asset_mark()
bpy.ops.object.select_all(action='SELECT')
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.overlay.show_overlays=False
   area.spaces.active.shading.color_type='MATERIAL'
   area.spaces.active.region_3d.view_location=(16,18,0)
   area.spaces.active.region_3d.view_distance=65
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Harbor.blend'))

