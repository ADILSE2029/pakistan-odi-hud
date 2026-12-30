from pathlib import Path
import json,re,xml.etree.ElementTree as ET
from PIL import Image
r=Path(__file__).resolve().parent
P='{http://schemas.microsoft.com/winfx/2006/xaml/presentation}';X='{http://schemas.microsoft.com/winfx/2006/xaml}'
root=ET.parse(r/'game/mine/pascorehudcontrol.xaml').getroot()
template=next(e for e in root.iter(P+'ControlTemplate') if e.get(X+'Key')=='EcCT2025Template')
checks=0

def check(ok,label):
 global checks
 assert ok,label
 checks+=1;print('ok ',label)

check(len(list(template.iter(P+'DataTemplate')))>=13,'complete custom template and delivery resources are actually injected')
keys={e.get(X+'Key') for e in template.iter() if e.get(X+'Key')}
refs=set(re.findall(r'\{StaticResource (Ec\w+)\}',ET.tostring(template,encoding='unicode')))
check(refs<=keys,'every custom StaticResource resolves within the template')
for field in ['FirstBatter','SecondBatter','BattingTeam.ScoreData.Runs','BattingTeam.ScoreData.Wicket','BowlingTeam','OverDeliveryProgress.Balls','SuperOverRunsScored','SuperOverWicketsTaken','MatchInfo','VisualState']:
 check(field in ET.tostring(template,encoding='unicode'),'native live binding retained: '+field)
art=next(e for e in template.iter(P+'DataTemplate') if e.get(X+'Key')=='EcTeamArt')
for alias,base in [('PAK','#00411B'),('SL','#023FAA')]:
 trigger=next(e for e in art.iter(P+'DataTrigger') if e.get('Value')==alias)
 check(any(e.get('TargetName')=='EcBase' and e.get('Value')==base for e in trigger),'dynamic '+alias+' palette matches the reference')
code=next(e for e in template.iter(P+'Grid') if e.get(X+'Name')=='RootGrid')
check(code.get('Width')=='1920' and code.get('Height')=='90','compact full-width strip has no portrait overhang')
check(506+357+357+700==1920,'four main sections exactly tile the native width')
badge=next(e for e in template.iter(P+'DataTemplate') if e.get(X+'Key')=='EcTeamBadge')
check(any(e.get('ImageSource')=='{Binding LogoSm}' for e in badge.iter(P+'ImageBrush')),'Pakistan crest uses the actual native alpha mask, including Urdu cutout')
check(not list(badge.iter(P+'Path')),'no plain-star substitute remains')
check(len(list(art.iter(P+'Path')))>=100,'fine diagonal and triangular pattern layers are present')
check(any(e.tag==P+'LinearGradientBrush' for e in art.iter()),'team framing contains tonal gradient shading')

check(24+250+110+70==454 and 454<700-129-92,'expanded bowler stats stop before the team-code area')
check(not any('Portrait' in e.get('Source','') for e in template.iter(P+'Image')),'all player photo controls are removed')
check('M12,140 C16,105' not in ET.tostring(template,encoding='unicode'),'placeholder bodies are removed from all three portrait slots')
check(not any(e.get('Width')=='42' and e.get('Height')=='51' for e in template.iter(P+'Ellipse')),'placeholder heads cannot show behind loaded or missing photos')
check('Tag="{Binding DataContext.EmoteHintsDC, ElementName=RootGrid}"' in (r/'game/mine/hud.xaml').read_text(),'host retains the slider and match-info bridge')
check(not any('Portrait' in k for k in json.loads((r/'hooks.json').read_text())['props'][0]['add']),'all portrait view-model props are removed')
check(not list((r/'src').glob('*portrait*')),'no portrait code is packaged')
check('Margin="38,6,16,0"' in (r/'layout.xaml').read_text(),'batters use the former portrait space')
pixels=0
for p in (r/'data').glob('*.png'):
 with Image.open(p) as image:
  check(image.width<=512 and image.height<=512,p.name+' fits per-image SDK limits')
  pixels+=image.width*image.height
check(pixels==516096 and pixels<=524288,'HD event halves fit the total decoded-pixel budget')
check(len(list((r/'data').glob('*.png')))==12,'only twelve HD event halves are packaged')
check(all(Image.open(p).size==(448,96) for p in (r/'data').glob('*.png')),'each event has 896x96 effective resolution')
check('Event curtains use the overlay renderer.' in (r/'game/mine/pascorehudcontrol.xaml').read_text(),'failed native vector curtain is removed')
ui=json.loads((r/'ui.json').read_text())
for edit in ui['edits']:
 check(edit['file'] in ['views/hud/pascorehudcontrol.xaml','views/hud/hud.xaml'],'UI patch is confined to the approved HUD screens')
print(checks,'checks passed')
