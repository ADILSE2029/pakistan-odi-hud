"""Static layout review from the built XAML art and actual event PNG halves.

Native fonts/layout still need a game test. No player imagery is used.
"""
from pathlib import Path
import xml.etree.ElementTree as ET
import base64,html,io
from PIL import Image
r=Path(__file__).resolve().parent
P='{http://schemas.microsoft.com/winfx/2006/xaml/presentation}';X='{http://schemas.microsoft.com/winfx/2006/xaml}'
root=ET.parse(r/'game/mine/pascorehudcontrol.xaml').getroot()
art=next(e for e in root.iter(P+'DataTemplate') if e.get(X+'Key')=='EcTeamArt')
canvas=next(art.iter(P+'Canvas'))
def team_art(team):
 overrides={}
 for t in art.iter(P+'DataTrigger'):
  if t.get('Value')==team:
   for e in t:
    if e.get('Property')=='Fill':overrides[e.get('TargetName')]=e.get('Value')
 out=[]
 for e in canvas:
  tag=e.tag.split('}')[-1];at={};fill=overrides.get(e.get(X+'Name'),e.get('Fill','none'))
  if tag=='Rectangle' and list(e):out.append('<rect width="506" height="90" fill="url(#shade)"/>');continue
  if fill.startswith('{'):fill='#00411B'
  at.update(fill=fill,opacity=e.get('Opacity','1'),stroke=e.get('Stroke','none'))
  if e.get('StrokeThickness'):at['stroke-width']=e.get('StrokeThickness')
  if tag=='Rectangle':kind='rect';at.update(x=e.get('Canvas.Left','0'),y=e.get('Canvas.Top','0'),width=e.get('Width'),height=e.get('Height'))
  elif tag=='Path':kind='path';at['d']=e.get('Data')
  else:continue
  out.append('<'+kind+' '+' '.join(k+'="'+html.escape(v,quote=True)+'"' for k,v in at.items())+'/>')
 return ''.join(out)
def png(image):
 buf=io.BytesIO();image.save(buf,format='PNG');return 'data:image/png;base64,'+base64.b64encode(buf.getvalue()).decode()
def logo(team):
 name='pakistan' if team=='PAK' else 'sri-lanka'
 uri='data:image/png;base64,'+base64.b64encode((r/'game/preview-badges'/f'{name}.png').read_bytes()).decode()
 return f'<image width="90" height="90" href="{uri}"'+(' filter="url(#whiteBadge)"' if team=='PAK' else '')+'/>'
def event_svg(kind):
 image=Image.new('RGBA',(896,96))
 for i,side in enumerate(['left','right']):
  with Image.open(r/'artwork'/f'{kind}-{side}.png') as part:image.paste(part,(448*i,0))
 return f'<image width="714" height="90" preserveAspectRatio="none" href="{png(image)}"/>'
def row(reverse=False,event=None):
 left,right=('SL','PAK') if reverse else ('PAK','SL')
 names=('AVISHKA','KAMINDU') if reverse else ('M. RIZWAN','B. AZAM')
 src='<svg viewBox="0 0 1920 90"><defs><linearGradient id="shade"><stop stop-color="black" stop-opacity=".22"/><stop offset=".28" stop-color="black" stop-opacity="0"/><stop offset="1" stop-color="black" stop-opacity=".208"/></linearGradient><filter id="whiteBadge"><feFlood flood-color="white" result="ink"/><feComposite in="ink" in2="SourceAlpha" operator="in"/></filter><linearGradient id="silver" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#B4B8BA"/><stop offset=".55" stop-color="#E1E2E2"/><stop offset="1" stop-color="#B0B5B5"/></linearGradient></defs>'
 src+=team_art(left)+'<g transform="translate(1920 0) scale(-1.3834 1)">'+team_art(right)+'</g>'
 src+='<g transform="translate(40 4) scale(.88)">'+logo(left)+'</g>'
 src+=f'<text x="160" y="64" fill="'+('#79EF6D' if left=='PAK' else '#EFE23A')+'" font-size="53">'+left+'</text>'
 src+='<text x="399" y="42" text-anchor="middle" fill="white" font-size="43">'+('72-0' if reverse else '8-1')+'</text><text x="346" y="78" fill="white" font-size="30">'+('12.5' if reverse else '1.0')+'</text><rect x="416" y="54" width="44" height="30" fill="#00E5FC"/><text x="420" y="78" font-size="27">P1</text>'
 for i,name in enumerate(names):
  x=506+357*i
  src+=f'<rect x="{x}" width="357" height="90" fill="url(#silver)"/><path d="M{x},90 L{x+104},0 H{x+170} L{x+66},90 Z" fill="white" opacity=".14"/>'
  if not event:
   src+=f'<text x="{x+38}" y="33" font-size="31">{name}</text><text x="{x+38}" y="79" font-size="39">'+(('31' if i==0 else '36') if reverse else ('7' if i==0 else '0'))+'</text>'
   src+=f'<text x="{x+92}" y="77" font-size="25">'+(('34' if i==0 else '43') if reverse else ('4' if i==0 else '0'))+'</text>'
   if i==0:src+=f'<path d="M{x+14},32 l14,-21 4,3 -13,22 Z" fill="#080B0D"/>'
  src+=f'<rect x="{x+356}" width="1" height="90" fill="#4A4A4A"/>'
 src+='<text x="1244" y="37" fill="white" font-size="29">'+('ARAFAT' if reverse else 'A. FERNANDO')+'</text><text x="1604" y="39" text-anchor="end" fill="white" font-size="37">0-0</text><text x="1674" y="39" text-anchor="end" fill="white" font-size="24">0.0</text>'
 src+='<text x="1699" y="66" fill="'+('#79EF6D' if right=='PAK' else '#EFE23A')+'" font-size="53">'+right+'</text><g transform="translate(1800 4) scale(.88)">'+logo(right)+'</g>'
 for i,v in enumerate(['1','4','•','1','WD','1']):
  src+=f'<rect x="{1244+i*33}" y="53" width="29" height="29" fill="'+('#F5F8EF' if v=='4' else '#028B0C')+'"/><text x="'+str(1258+i*33)+'" y="75" text-anchor="middle" fill="'+('#12780A' if v=='4' else 'white')+'" font-size="'+('16' if v=='WD' else '23')+'">'+v+'</text>'
 if event:src+='<g transform="translate(506 0)">'+event_svg(event)+'</g>'
 return src+'</svg>'
body='''<!doctype html><html><meta charset="utf-8"><style>*{box-sizing:border-box}body{margin:0;background:#15191c;color:#e8ebed;font-family:Arial,sans-serif;padding:35px 24px}h1{font-size:24px;margin:0 0 8px}p{color:#aebabe;font-size:14px;margin:0 0 28px}.row{margin:25px 0 38px}h2{font-size:13px;letter-spacing:1px;color:#aebabe;margin:0 0 12px}svg{width:100%;display:block;font-family:'Arial Narrow',Impact,sans-serif;font-weight:bold}.events{display:flex;gap:12px;flex-wrap:wrap}.footer{margin-top:24px;font-size:13px;color:#c6d0d2}</style><h1>TRI-SERIES HUD / 0.4.0 / NO PLAYER IMAGES</h1><p>Rebalanced text layout and 896 × 96 event artwork. Static preview uses the actual packaged event pixels and built team framing.</p>'''
for title,args in [('PAKISTAN BATTING',{}),('SRI LANKA BATTING / TEAM COLOURS SWAP',{'reverse':True}),('WICKET CURTAIN',{'event':'wicket'})]:body+='<div class="row"><h2>'+title+'</h2>'+row(**args)+'</div>'
body+='<div class="events">'
for kind in ['four','six','noball','wide','freehit']:body+='<svg style="width:31%" viewBox="0 0 714 90">'+event_svg(kind)+'</svg>'
body+='</div><div class="footer">Native score bindings and fonts remain game-driven. No player photos or placeholder silhouettes. This is a static layout review, not an in-game screenshot.</div></html>'
(r/'preview').mkdir(exist_ok=True);(r/'preview/build-layout.html').write_text(body,encoding='utf-8')
print(r/'preview/build-layout.html')
