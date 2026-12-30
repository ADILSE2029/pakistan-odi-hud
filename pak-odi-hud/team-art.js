'use strict';
// Original geometric framing. Badge pixels come from the live native team
// image, including the transparent calligraphy inside Pakistan's star.
const palettes = [
 ['PAK','#00411B','#027F05','#79EF6D'],['Pak','#00411B','#027F05','#79EF6D'],
 ['Pakistan','#00411B','#027F05','#79EF6D'],['PAKISTAN','#00411B','#027F05','#79EF6D'],
 ['SL','#023FAA','#00C4E8','#EFE23A'],['SRI','#023FAA','#00C4E8','#EFE23A'],
 ['SRI LANKA','#023FAA','#00C4E8','#EFE23A'],['Sri Lanka','#023FAA','#00C4E8','#EFE23A'],
 ...[[['IND','India','INDIA'],'#0644A8','#F58326','#FFFFFF'],
    [['NZ','NZL','New Zealand','NEW ZEALAND'],'#171C24','#697785','#FFFFFF'],
    [['BAN','Bangladesh','BANGLADESH'],'#00533F','#DF2937','#FFFFFF'],
    [['AFG','Afghanistan','AFGHANISTAN'],'#0755A7','#DF2937','#FFFFFF'],
    [['AUS','Australia','AUSTRALIA'],'#174B32','#E8C72C','#F5DC45'],
    [['ENG','England','ENGLAND'],'#0E244C','#D82D45','#FFFFFF'],
    [['SA','RSA','South Africa','SOUTH AFRICA'],'#064C3F','#E5C429','#F2D342']
   ].flatMap(([names,...colours])=>names.map(name=>[name,...colours]))
];
function flagTemplate() {
 const lines = Array.from({length:27},(_,i)=>{
   const x=13+i*4.1;
   return `<Path Data="M${x},3 L${x+79},87" Stroke="White" StrokeThickness="0.65" Opacity="${(0.025+(26-i)*0.004).toFixed(3)}"/>`;
 }).join('');
 const triangles = Array.from({length:84},(_,i)=>{
   const col=i%14,row=Math.floor(i/14),x=19+col*12.5+row*3,y=13+row*12;
   const a=(0.025+row*.012+col*.002).toFixed(3);
   return `<Path Data="M${x},${y+3} L${x+3},${y-2} L${x+6},${y+3} Z" Fill="White" Opacity="${a}"/>`;
 }).join('');
 const triggers=palettes.map(([name,base,accent])=>`<DataTrigger Binding="{Binding ShortName}" Value="${name}"><Setter TargetName="EcBase" Property="Fill" Value="${base}"/><Setter TargetName="EcRibbon" Property="Fill" Value="${accent}"/><Setter TargetName="EcRibbon2" Property="Fill" Value="${accent}"/><Setter TargetName="EcRibbon3" Property="Fill" Value="${accent}"/><Setter TargetName="EcEdge" Property="Fill" Value="${accent}"/></DataTrigger>`).join('');
 const labelTriggers=palettes.map(([name,b,a,c])=>`<DataTrigger Binding="{Binding ShortName}" Value="${name}"><Setter TargetName="EcCode" Property="Foreground" Value="${c}"/></DataTrigger>`).join('');
 const pakistan=palettes.filter(p=>p[1]==='#00411B').map(([name])=>`<DataTrigger Binding="{Binding ShortName}" Value="${name}"><Setter TargetName="EcNativeBadge" Property="Visibility" Value="Collapsed"/><Setter TargetName="EcPakistanBadge" Property="Visibility" Value="Visible"/></DataTrigger>`).join('');
 return `<DataTemplate x:Key="EcTeamArt"><Viewbox Stretch="Fill"><Canvas Width="506" Height="90" ClipToBounds="True">
 <Rectangle x:Name="EcBase" Width="506" Height="90" Fill="{Binding Color, Converter={StaticResource ColorToSolidColorBrushConverter}}"/>
 <Rectangle Width="506" Height="90"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#38000000" Offset="0"/><GradientStop Color="#00000000" Offset="0.28"/><GradientStop Color="#35000000" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
 <Path x:Name="EcRibbon" Data="M0,12 L109,90 H69 L0,43 Z" Fill="#17867F" Opacity="0.77"/>
 <Path x:Name="EcRibbon2" Data="M15,0 H59 L170,90 H125 Z" Fill="#17867F" Opacity="0.21"/>
 <Path x:Name="EcRibbon3" Data="M127,0 H151 L257,90 H230 Z" Fill="#17867F" Opacity="0.12"/>
 <Path Data="M18,0 H102 L212,90 H164 Z" Fill="Black" Opacity="0.13"/>
 ${triangles}${lines}
 <Path Data="M157,0 H202 L307,90 H270 Z" Fill="White" Opacity="0.025"/>
 <Rectangle x:Name="EcEdge" Width="17" Height="90" Fill="#10C7CD"/>
 </Canvas></Viewbox><DataTemplate.Triggers>${triggers}</DataTemplate.Triggers></DataTemplate>
 <DataTemplate x:Key="EcTeamBadge"><Grid>
 <Image x:Name="EcNativeBadge" Source="{Binding LogoSm}" Stretch="Uniform"/>
 <Rectangle x:Name="EcPakistanBadge" Fill="White" Visibility="Collapsed"><Rectangle.OpacityMask><ImageBrush ImageSource="{Binding LogoSm}" Stretch="Uniform"/></Rectangle.OpacityMask></Rectangle>
 </Grid><DataTemplate.Triggers>${pakistan}</DataTemplate.Triggers></DataTemplate>
 <DataTemplate x:Key="EcTeamCode"><TextBlock x:Name="EcCode" Text="{Binding ShortName, Converter={StaticResource UppercaseConverter}}" Foreground="White" FontFamily="{StaticResource FontFamily_HelveticaNeueLTStd-BdCn}" FontWeight="Bold" FontSize="53" VerticalAlignment="Center"/><DataTemplate.Triggers>${labelTriggers}</DataTemplate.Triggers></DataTemplate>`;
}
module.exports={flagTemplate,palettes};
