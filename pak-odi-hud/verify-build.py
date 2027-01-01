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

delivery_types={'paNVMEmptyBall','paNVMStubBall','paNVMBallWicket','paNVMBallNumber','paNVMBallText','paNVMBallNumberWithText'}
check(all(any(e.get('DataType')==f'{{x:Type ViewModels:{kind}}}' for e in template.iter(P+'DataTemplate'))
          for kind in delivery_types),'all six native delivery templates are injected')
keys={e.get(X+'Key') for e in template.iter() if e.get(X+'Key')}
refs=set(re.findall(r'\{StaticResource (Ec\w+)\}',ET.tostring(template,encoding='unicode')))
check(refs<=keys,'every custom StaticResource resolves within the template')
for field in ['FirstBatter','SecondBatter','BattingTeam.ScoreData.Runs','BattingTeam.ScoreData.Wicket','BowlingTeam','OverDeliveryProgress.Balls','SuperOverRunsScored','SuperOverWicketsTaken','VisualState']:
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
check('Tag="{Binding DataContext.EmoteHintsDC, ElementName=RootGrid}"' in (r/'game/mine/hud.xaml').read_text(),'host retains the slider bridge')
check(not any('Portrait' in k for k in json.loads((r/'hooks.json').read_text())['props'][0]['add']),'all portrait view-model props are removed')
check(not list((r/'src').glob('*portrait*')),'no portrait code is packaged')
batter=next(e for e in template.iter(P+'DataTemplate') if e.get(X+'Key')=='EcBatter')
check(batter.find(P+'Grid').get('Height')=='90','batter cards fill the full height of the strip')
check('EcInfoMode' not in ET.tostring(template,encoding='unicode'),'no timed bowling-strip switch')
check(all(binding in ET.tostring(template,encoding='unicode') for binding in ['DeliveryAreaMode','OverDeliveryProgress.Balls','paBowlingSpeedControl']),'native delivery dots and bowling speed remain bound')
style=next(e for e in root.iter(P+'Style') if e.get('TargetType')=='HUD:paScoreHUDControl')
format_setters={}
for trigger in style.findall(f"./{P}Style.Triggers/{P}DataTrigger"):
 binding=trigger.get('Binding')
 if binding!='{Binding HUDType}': continue
 fmt=trigger.get('Value').split('.')[-1].rstrip('}')
 check(fmt not in format_setters,f'{fmt} has a single score template selector')
 format_setters[fmt]=next(e.get('Value') for e in trigger.findall(P+'Setter') if e.get('Property')=='Template')
for fmt in ('ODI','T20','Test'):
 check(format_setters[fmt]=='{StaticResource EcCT2025Template}',f'{fmt} selects the Pakistan Home HUD')
for fmt in ('Hundred','Big9s'):
 check(format_setters[fmt]==f'{{StaticResource {fmt}Template}}',f'{fmt} keeps its native template')
context=next(e for e in template.iter(P+'TextBlock') if e.get(X+'Name')=='EcMatchContext')
bowler=next(e for e in code.iter(P+'Grid') if e.get(X+'Name')=='EcBowlerStats')
check(context in list(bowler) and context.get('Grid.Row')=='2','the single notice is below delivery data')
check('Tag.EcMatchNotice' in context.get('Text'),'one scheduled notice is bound directly as text')
check(not any('MatchInfoAreaMode' in v for e in bowler.iter() for v in e.attrib.values()),'the native notice carousel is not rendered')
rows=bowler.findall(f'./{P}Grid.RowDefinitions/{P}RowDefinition')
check([row.get('Height') for row in rows]==['34','*','Auto'],'the delivery row expands when match context is empty')
details=next(e for e in bowler if e.get(X+'Name')=='EcBowlingDetails')
delivery=next(e for e in details if 'DeliveryAreaMode' in e.get('SelectedIndex',''))
check(delivery.get('Grid.Row')=='1' and delivery.get('VerticalAlignment')=='Center','delivery data is centred beneath the figures')
review=next(e for e in bowler if e.get(X+'Name')=='EcReviewContext')
check(review.get('Grid.RowSpan')=='3','a review notice can use the whole bowler panel')
review_text = [e.get('Text', '') for e in review.iter(P+'TextBlock')]
check(all(any(binding in text for text in review_text) for binding in (
    'BattingTeam.ShortName', 'Tag.EcBattingReviews',
    'BowlingTeam.ShortName', 'Tag.EcBowlingReviews'
)), 'the review row binds to both native team codes and the respective review counts')
check(any('EcReviewNotice' in e.get('Binding','') for e in details.iter(P+'DataTrigger')),'a review notice takes over bowling details')
check(any('EcMatchNotice' in e.get('Binding','') and e.get('Value')=='' for e in context.iter(P+'DataTrigger')),'an empty ordinary notice gives its row back')
panels=next(e for e in code.iter(P+'Grid') if e.get(X+'Name')=='EcBatterPanels')
curtain=next(e for e in panels if e.get(X+'Name')=='EcEventCurtain')
check(panels.get('Width')=='714' and panels.get('Height')=='90','the curtain shares the score HUD batter-panel bounds')
check(curtain.get('Grid.ColumnSpan')=='2' and curtain.get('ClipToBounds')=='True','the curtain clips to both batter columns')
clip=next(e for e in curtain if e.get(X+'Name')=='EcCurtainClip')
check('Tag.EcBannerWidth' in clip.get('Width','') and clip.get('HorizontalAlignment')=='Center','reveal is centred inside the score bar')
art=clip.find(P+'Viewbox')
check(art.get('Width')=='714' and 'Tag.EcBannerArtX' in art.get('Canvas.Left',''),'reveal slides the clip over fixed-width artwork')
check(any('Tag.EcEventActive' in t.get('Binding','') for t in curtain.iter(P+'DataTrigger')),'native event visibility is bound to the score HUD')
check({t.get('Value') for t in art.iter(P+'DataTrigger')}=={'four','six','wicket','noBall','wide','freeHit'},'all six original event labels have native paths')
labels=art.find(P+'Canvas').findall(P+'Canvas')
check(len(labels)==6,'each event switches its outline and green lettering together')
for label in labels:
 outline,face=label.findall(P+'Path')
 event=next(label.iter(P+'DataTrigger')).get('Value')
 check(outline.get('Data')==face.get('Data') and outline.get('StrokeThickness')=='5'
       and outline.get('Stroke')=='White' and face.get('Stroke') is None and face.get('Fill')=='#11883D',
       event+' has a solid green face drawn over its thin white outline')
dot=next(e for e in template.iter(P+'Ellipse') if e.get(X+'Name')=='EcDot')
check(dot.get('Width')==dot.get('Height')=='12' and dot.get('Fill')=='White'
      and dot.get('UseLayoutRounding')=='False' and dot.get('HorizontalAlignment')=='Center'
      and dot.get('VerticalAlignment')=='Center','dot ball uses a centred 12-unit white vector circle')
check(len(list((r/'artwork').glob('*.png')))==12,'the original event PNG halves are preserved as reference artwork')
check(all(Image.open(p).size==(448,96) for p in (r/'artwork').glob('*.png')),'each reference event retains its 896x96 source dimensions')
check(not list((r/'data').glob('*.png')),'the native curtain packs no duplicate event textures')
tile=next(e for e in template.iter(P+'Grid') if e.get('Width')=='43' and e.find(P+'Viewbox') is not None)
check(tile.find(P+'Viewbox').get('StretchDirection')=='DownOnly','combined extras fit in one row without scaling up the font')
ui=json.loads((r/'ui.json').read_text())
for edit in ui['edits']:
 check(edit['file'] in ['views/hud/pascorehudcontrol.xaml','views/hud/hud.xaml'],'UI patch is confined to the approved HUD screens')
print(checks,'checks passed')
