'use strict';

// Build the editable template into a local copy of the user's stock screen.
// The SDK then generates and validates the distributable text patches.
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const root = __dirname;
const sdkCli = 'extracover-sdk-0.4.0-beta.1-windows/extracover-sdk-0.4.0-beta.1/bin/ec-feature.js';
const cli = ['..', '../..'].map(parent => path.resolve(root, parent, sdkCli)).find(candidate => fs.existsSync(candidate));
if (!cli) throw new Error('Extra Cover SDK CLI not found in the parent directories.');
const file = 'views/hud/pascorehudcontrol.xaml';
const stockPath = path.join(root, 'game/xaml', file);
const editedPath = path.join(root, 'game/mine/pascorehudcontrol.xaml');

const { flagTemplate } = require('./team-art.js');

function deliveryTemplates() {
 const text=(binding,size)=>`<TextBlock Style="{StaticResource EcCTText}" Foreground="White" FontSize="${size}" HorizontalAlignment="Center" VerticalAlignment="Center" Text="{Binding ${binding}}"/>`;
 const extra='Text, Converter={StaticResource UppercaseConverter}';
 const tile=(type,body,fill='#138548',triggers='',width=30)=>`<DataTemplate DataType="{x:Type ViewModels:${type}}"><Grid Width="${width}" Height="28" Margin="0,0,4,0" UseLayoutRounding="True"><Rectangle x:Name="EcBallTile" RadiusX="2" RadiusY="2" Fill="${fill}"/>${body}</Grid>${triggers}</DataTemplate>`;
 return [tile('paNVMEmptyBall','', 'Transparent'),tile('paNVMStubBall','', 'Transparent'),
 tile('paNVMBallWicket','<TextBlock Style="{StaticResource EcCTText}" Foreground="White" FontSize="22" Text="W" HorizontalAlignment="Center"/>','#11663B'),
 tile('paNVMBallNumber',`<Ellipse x:Name="EcDot" Width="12" Height="12" HorizontalAlignment="Center" VerticalAlignment="Center" UseLayoutRounding="False" Fill="White" Visibility="Collapsed"/><TextBlock x:Name="EcNumber" Style="{StaticResource EcCTText}" FontSize="22" Foreground="White" HorizontalAlignment="Center" Text="{Binding Number}"/>`,'#138548',`<DataTemplate.Triggers><DataTrigger Binding="{Binding Number}" Value="0"><Setter TargetName="EcDot" Property="Visibility" Value="Visible"/><Setter TargetName="EcNumber" Property="Visibility" Value="Collapsed"/></DataTrigger><DataTrigger Binding="{Binding Number}" Value="4"><Setter TargetName="EcBallTile" Property="Fill" Value="#F2F7F2"/><Setter TargetName="EcNumber" Property="Foreground" Value="#0E5A35"/></DataTrigger><DataTrigger Binding="{Binding Number}" Value="6"><Setter TargetName="EcBallTile" Property="Fill" Value="#F2F7F2"/><Setter TargetName="EcNumber" Property="Foreground" Value="#0E5A35"/></DataTrigger></DataTemplate.Triggers>`),
 tile('paNVMBallText',`<Viewbox Margin="3,0" StretchDirection="DownOnly">${text(extra,17)}</Viewbox>`,'#11663B'),
 tile('paNVMBallNumberWithText',`<Viewbox Margin="3,0" StretchDirection="DownOnly"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource EcCTText}" Foreground="White" FontSize="17" Text="{Binding Number}" Margin="0,0,3,0"/>${text(extra,17)}</StackPanel></Viewbox>`,'#11663B','',43)].join('\n');
}

function eventCurtain() {
    const lettering = JSON.parse(fs.readFileSync(path.join(root, 'artwork/event-lettering.json'), 'utf8').replace(/^\uFEFF/, ''));
    const keys = { four: 'four', six: 'six', wicket: 'wicket', noBall: 'noball', wide: 'wide', freeHit: 'freehit' };
    const bind = (field, fallback) => `{Binding Tag.${field}, RelativeSource={RelativeSource TemplatedParent}, FallbackValue=${fallback}}`;
    const dots = Array.from({length: 5}, (_, row) => Array.from({length: 17}, (_, col) =>
        `M${286.5 + col * 13},${75 + row * 12} A1.5,1.5 0 1 0 ${286.5 + col * 13},${78 + row * 12} A1.5,1.5 0 1 0 ${286.5 + col * 13},${75 + row * 12} Z`).join(' ')).join(' ');
    // Noesis paints a shape's stroke over its fill. Keep the green lettering in front.
    const words = Object.entries(keys).map(([event, asset]) =>
        `<Canvas Width="512" Height="128">
            <Canvas.Style><Style TargetType="Canvas"><Setter Property="Visibility" Value="Collapsed"/>
                <Style.Triggers><DataTrigger Binding="${bind('EcBannerKind', 'none')}" Value="${event}">
                    <Setter Property="Visibility" Value="Visible"/>
                </DataTrigger></Style.Triggers>
            </Style></Canvas.Style>
            <Path Data="${lettering[asset]}" Fill="White" Stroke="White" StrokeThickness="5" StrokeLineJoin="Round"/>
            <Path Data="${lettering[asset]}" Fill="#11883D"/>
        </Canvas>`).join('\n');
    return `<Grid x:Name="EcEventCurtain" Grid.ColumnSpan="2" ClipToBounds="True" IsHitTestVisible="False">
        <Grid.Style><Style TargetType="Grid"><Setter Property="Visibility" Value="Collapsed"/>
            <Style.Triggers><DataTrigger Binding="${bind('EcEventActive', 'False')}" Value="True">
                <Setter Property="Visibility" Value="Visible"/>
            </DataTrigger></Style.Triggers>
        </Style></Grid.Style>
        <Rectangle Fill="#F0FCF7" Opacity="${bind('EcBannerFlash', 0)}"/>
        <Canvas x:Name="EcCurtainClip" Width="${bind('EcBannerWidth', 0)}" Height="90" HorizontalAlignment="Center" ClipToBounds="True">
            <Viewbox Canvas.Left="${bind('EcBannerArtX', 0)}" Width="714" Height="90" Stretch="Fill">
                <Canvas Width="512" Height="128" ClipToBounds="True">
                    <Rectangle Width="512" Height="128"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
                        <GradientStop Offset="0" Color="#A9AFB1"/><GradientStop Offset="1" Color="#E2E5E4"/>
                    </LinearGradientBrush></Rectangle.Fill></Rectangle>
                    <Path Data="M0,128 L155,0 H275 L120,128 Z" Fill="#23FFFFFF"/>
                    <Path Data="${dots}" Fill="#64FFFFFF"/>
                    ${words}
                </Canvas>
            </Viewbox>
        </Canvas>
    </Grid>`;
}

let layout = fs.readFileSync(path.join(root, 'layout.xaml'), 'utf8');
layout = layout.replace('<!-- EC_FLAGS -->', flagTemplate());
layout = layout.replace('<!-- EC_EVENTS -->', eventCurtain());
layout = layout.replace('<!-- EC_DELIVERY_TEMPLATES -->', deliveryTemplates());
const template = layout.slice(layout.indexOf('<ControlTemplate '), layout.lastIndexOf('</ResourceDictionary>'));
const stock = fs.readFileSync(stockPath, 'utf8').replace(/\r\n/g, '\n');
const anchor = '            <!--  TEST  -->';
if (stock.split(anchor).length !== 2) throw new Error('The native template anchor changed. Pull the current game files.');
const styleAnchor = '<Style TargetType="HUD:paScoreHUDControl">';
const styleStart = stock.indexOf(styleAnchor);
if (styleStart < 0 || stock.indexOf(styleAnchor, styleStart + 1) >= 0) throw new Error('The HUD style is ambiguous.');
let edited = stock.replace(anchor, `${template}\n${anchor}`);
const triggerStart = edited.indexOf('<Style.Triggers>', edited.indexOf(styleAnchor));
if (triggerStart < 0) throw new Error('The score HUD style triggers moved.');
const insertAt = triggerStart + '<Style.Triggers>'.length;
const scoreTemplate = '<Setter Property="Template" Value="{StaticResource EcCT2025Template}" />';
const triggers = ['ODI', 'Test'].map(format => `\n                    <DataTrigger Binding="{Binding HUDType}" Value="{x:Static ViewModels:HUDType.${format}}">\n                        ${scoreTemplate}\n                    </DataTrigger>`).join('');
const t20Setter = '<Setter Property="Template" Value="{StaticResource T20Template}" />';
const stockTriggers = edited.slice(insertAt);
if (stockTriggers.split(t20Setter).length !== 2) throw new Error('The native T20 HUD template selector changed.');
edited = edited.slice(0, insertAt) + triggers + stockTriggers.replace(t20Setter, scoreTemplate);
fs.mkdirSync(path.dirname(editedPath), { recursive: true });
fs.writeFileSync(editedPath, edited);

const result = spawnSync(process.execPath, [cli, 'ui-diff', file, stockPath, editedPath, root], { stdio: 'inherit', windowsHide: true });
if (result.error) throw result.error;
if (result.status !== 0) process.exit(result.status || 1);

const hostFile = 'views/hud/hud.xaml';
const hostStockPath = path.join(root, 'game/xaml', hostFile);
const hostEditedPath = path.join(root, 'game/mine/hud.xaml');
const hostStock = fs.readFileSync(hostStockPath, 'utf8');
const control = '<HUD:paScoreHUDControl />';
if (hostStock.split(control).length !== 2) throw new Error('The score HUD host control changed.');
const positionedControl = `<HUD:paScoreHUDControl Tag="{Binding DataContext.EmoteHintsDC, ElementName=RootGrid}">
                <HUD:paScoreHUDControl.RenderTransform>
                    <TranslateTransform Y="{Binding DataContext.EmoteHintsDC.EcHudOffset, ElementName=RootGrid}" />
                </HUD:paScoreHUDControl.RenderTransform>
            </HUD:paScoreHUDControl>`;
fs.writeFileSync(hostEditedPath, hostStock.replace(control, positionedControl));
const hostResult = spawnSync(process.execPath, [cli, 'ui-diff', hostFile, hostStockPath, hostEditedPath, root], { stdio: 'inherit', windowsHide: true });
if (hostResult.error) throw hostResult.error;
process.exitCode = hostResult.status;
