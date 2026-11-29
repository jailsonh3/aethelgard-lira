from PIL import Image
from scipy.ndimage import binary_propagation, binary_fill_holes, label, distance_transform_edt
from pathlib import Path
import urllib.request
import numpy as np
root=Path(__file__).resolve().parents[1]
sources=root/'source_art'
sources.mkdir(exist_ok=True)
urls={
'characters':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/a1bb64bd-f6b6-42d2-8137-c3bb52831858.png',
'terrain':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/b914b190-61cd-4bdf-b47a-ab732334a49a.png',
'effects':'https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/17927a24-371f-4c3a-bade-1ef61531fe37.png'}
def source(name):
 p=sources/(name+'.png')
 if not p.exists(): urllib.request.urlretrieve(urls[name],p)
 return Image.open(p).convert('RGBA')
def crop(im,box):
 w,h=im.size
 return im.crop(tuple(round(v*s) for v,s in zip(box,[w,h,w,h])))
def clean(im):
 a=np.array(im)
 rgb=a[:,:,:3].astype(float)
 sat=rgb.max(2)-rgb.min(2)
 light=rgb.mean(2)
 # Remove border-connected pale matte even when the input already has partial alpha.
 candidate=(sat<43)&(light>112)
 candidate |= a[:,:,3]<20
 seed=np.zeros(candidate.shape,bool)
 seed[0,:]=candidate[0,:]; seed[-1,:]=candidate[-1,:]
 seed[:,0]=candidate[:,0]; seed[:,-1]=candidate[:,-1]
 bg=binary_propagation(seed,mask=candidate)
 a[bg,3]=0
 a[(sat<24)&(light>150)&(a[:,:,3]<220),3]=0
 a[a[:,:,3]<40,3]=0
 # Remove tiny detached dust from opaque character crops.
 return Image.fromarray(a)
def save(im,name,canvas=False):
 p=root/'assets'/(name+'.png')
 p.parent.mkdir(parents=True,exist_ok=True)
 if canvas:
  im=clean(im)
  b=im.getbbox()
  if b: im=im.crop(b)
  # Preserve the common source pixel scale; do not normalize every pose independently.
  if im.width>268 or im.height>180: im.thumbnail((268,180),Image.Resampling.LANCZOS)
  out=Image.new('RGBA',(280,200))
  out.alpha_composite(im,((280-im.width)//2,185-im.height))
  im=out
 im.save(p)
c=source('characters')
# Manually delimited individual poses; no uniform grid across character rows.
groups={'idle':[(x,0,x+0.076,0.145) for x in [0.018,0.086,0.155,0.224,0.294]],
'walk':[(x,0,x+0.082,0.145) for x in [0.405,0.488,0.57,0.653,0.737,0.821,0.904]],
'jump':[(x,0.151,y,0.302) for x,y in [(0.012,0.085),(0.085,0.159),(0.16,0.227),(0.23,0.289)]],
'attack':[(x,0.15,y,0.301) for x,y in [(0.462,0.548),(0.548,0.65),(0.65,0.765),(0.765,0.89),(0.895,0.985)]],
'cast':[(x,0.305,y,0.465) for x,y in [(0.012,0.105),(0.11,0.21),(0.216,0.32),(0.327,0.45),(0.45,0.61),(0.61,0.79),(0.8,0.96)]]}
for group,boxes in groups.items():
 for i,box in enumerate(boxes): save(crop(c,box),f'lira/{group}_{i:02}',True)
for name,box in {'sage':(.01,.478,.13,.64),'smith':(.133,.478,.278,.64),'fragment':(.302,.506,.372,.625),'sentinel':(.58,.478,.70,.64),'syn':(.53,.64,.73,.835)}.items():
 save(clean(crop(c,box)),f'actors/{name}')
t=source('terrain')
for name,box in {'grass':(.093,.01,.172,.095),'stone':(.008,.008,.087,.095),'arch':(.005,.228,.16,.392),'banner':(.01,.4,.066,.51),'island':(.008,.518,.246,.611),'portal':(.134,.608,.234,.716),'gear':(.34,.729,.385,.775),'lever':(.455,.727,.501,.777),'hourglass':(.598,.814,.65,.876)}.items():
 save(crop(t,box),'terrain/'+name)
for name,box in {'bridge':(.382,.423,.548,.509),'ledge':(.126,.184,.225,.219),'vine':(.012,.882,.12,.979),'stairs':(.69,.327,.836,.409),'clockface':(.01,.722,.105,.82),'ruin':(.866,.245,.992,.322),'flowers':(.711,.886,.785,.927),'island2':(.255,.522,.376,.604),'island3':(.382,.522,.498,.611)}.items():
 save(crop(t,box),'terrain/'+name)
for name,box in {'sword':(.07,.85,.177,.98),'watch':(.213,.85,.31,.975),'crystal':(.65,.85,.74,.975),'portrait':(.043,.023,.078,.08)}.items():
 save(clean(crop(c,box)),'icons/'+name)
e=source('effects')
ys=[0,.104,.193,.272,.354,.425,.487,.578,.677,.75,.821,.904,1]
for r,name in enumerate(['clock','seal','dash','slash','pulse','enemy','burst','portal','gear','heal','hit','quest']):
 for col in range(8):
  save(clean(crop(e,(col/8+.004,ys[r]+.004,(col+1)/8-.004,ys[r+1]-.004))),f'effects/{name}_{col:02}')
print('Generated',len(list((root/'assets').rglob('*.png'))),'PNG assets from supplied artwork')

# Title ornament sampled directly from the author's menu reference (not a full screenshot).
menu_path=sources/'menu.webp'
if not menu_path.exists():
 urllib.request.urlretrieve('https://d2ol7oe51mr4n9.cloudfront.net/user_3MFSKlQbZUjdIlj6Oe9VCG1Di0f/5c114923-dc09-4565-aa35-d90e433e106e.png',menu_path)
m=crop(Image.open(menu_path).convert('RGBA'),(.041,.009,.391,.252))
a=np.array(m)
rgb=a[:,:,:3].astype(float)
gold=(rgb[:,:,0]>rgb[:,:,2]*1.13)&(rgb[:,:,0]>105)&(rgb[:,:,1]>65)
cyan=(rgb[:,:,2]>110)&(rgb[:,:,1]>120)&(rgb[:,:,1]>rgb[:,:,0]*1.35)
a[:,:,3]=np.where(gold|cyan,np.clip((rgb.max(2)-80)*2.3,0,255),0).astype('uint8')
save(Image.fromarray(a),'ui/title')
# Draw reusable, original ornamental button borders, keeping text and interaction in Godot.
from PIL import ImageDraw
for state in ['normal','selected']:
 b=Image.new('RGBA',(600,84))
 d=ImageDraw.Draw(b)
 selected=state=='selected'
 poly=[(20,2),(580,2),(598,20),(598,64),(580,82),(20,82),(2,64),(2,20)]
 d.polygon(poly,fill=(27,38,53,245) if not selected else (75,51,26,245),outline=(210,181,121,255),width=3)
 d.line([(25,8),(575,8),(590,23),(590,61),(575,76),(25,76),(10,61),(10,23),(25,8)],fill=(119,97,60,255),width=1)
 for x in [18,582]:
  d.polygon([(x,34),(x+8,42),(x,50),(x-8,42)],outline=(244,207,129,255),width=2)
 if selected:
  d.line([(35,5),(565,5)],fill=(255,231,169,255),width=3)
  d.line([(35,79),(565,79)],fill=(255,208,106,255),width=3)
 save(b,'ui/button_'+state)
# Strip transparent borders from architectural pieces, but preserve animation canvases.
for p in (root/'assets'/'terrain').glob('*.png'):
 im=Image.open(p).convert('RGBA')
 bbox=im.getchannel('A').point(lambda x:255 if x>105 else 0).getbbox()
 if bbox: im.crop(bbox).save(p)

# Transparent HUD / action glyphs: vector-like raster art at 2x resolution.
from PIL import ImageDraw
def glyph(name,draw_fn):
 im=Image.new('RGBA',(96,96)); d=ImageDraw.Draw(im)
 draw_fn(d)
 save(im,'icons/'+name)
gold=(246,213,143,255); blue=(105,221,242,255)
def arrow(d):
 d.line([(48,76),(48,20)],fill=gold,width=10)
 d.line([(24,44),(48,20),(72,44)],fill=gold,width=10,joint='curve')
glyph('jump',arrow)
def shield(d):
 d.polygon([(48,12),(77,24),(73,57),(61,73),(48,84),(35,73),(23,57),(19,24)],fill=(25,67,102,255),outline=gold,width=5)
 d.line([(48,23),(48,70)],fill=blue,width=5)
glyph('shield',shield)
def heart(d,filled=True):
 d.polygon([(12,39),(12,28),(20,18),(34,15),(48,28),(62,15),(76,18),(84,28),(84,39),(48,79)],fill=(216,67,91,255) if filled else (16,37,60,255),outline=gold,width=4)
 if filled: d.line([(23,30),(30,24),(36,25)],fill=(255,184,177,255),width=5)
glyph('heart',lambda d:heart(d,True))
glyph('heart_empty',lambda d:heart(d,False))
glyph('interact',lambda d:(d.polygon([(48,10),(86,48),(48,86),(10,48)],outline=gold,width=5),d.line([(48,29),(48,51)],fill=gold,width=7),d.ellipse((44,61,52,69),fill=gold)))
glyph('dash',lambda d:(d.line([(15,22),(42,48),(15,74)],fill=blue,width=8),d.line([(46,22),(73,48),(46,74)],fill=gold,width=8)))
# Additional enemy animation poses from the supplied character sheet.
for name,boxes in {'fragment':[(.302,.506,.372,.625),(.38,.506,.453,.625),(.464,.506,.566,.625)],'sentinel':[(.58,.478,.70,.64),(.71,.478,.835,.64),(.84,.478,.99,.64)],'syn':[(.01,.64,.155,.835),(.174,.64,.355,.835),(.36,.64,.52,.835),(.53,.64,.73,.835),(.75,.64,.99,.835)]}.items():
 for i,box in enumerate(boxes): save(clean(crop(c,box)),f'actors/{name}_{i:02}',True)
