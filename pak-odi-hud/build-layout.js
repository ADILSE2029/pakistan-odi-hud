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
 const tile=(type,body,fill='#028B0C',triggers='',width=29)=>`<DataTemplate DataType="{x:Type ViewModels:${type}}"><Grid Width="${width}" Height="29" Margin="0,0,4,0" UseLayoutRounding="True"><Rectangle x:Name="EcBallTile" Fill="${fill}"/>${body}</Grid>${triggers}</DataTemplate>`;
 return [tile('paNVMEmptyBall','', 'Transparent'),tile('paNVMStubBall','', 'Transparent'),
 tile('paNVMBallWicket','<TextBlock Style="{StaticResource EcCTText}" Foreground="White" FontSize="23" Text="W" HorizontalAlignment="Center"/>','#026D09'),
 tile('paNVMBallNumber',`<Ellipse x:Name="EcDot" Width="10" Height="10" Fill="White" Visibility="Collapsed"/><TextBlock x:Name="EcNumber" Style="{StaticResource EcCTText}" FontSize="23" Foreground="White" HorizontalAlignment="Center" Text="{Binding Number}"/>`,'#028B0C',`<DataTemplate.Triggers><DataTrigger Binding="{Binding Number}" Value="0"><Setter TargetName="EcDot" Property="Visibility" Value="Visible"/><Setter TargetName="EcNumber" Property="Visibility" Value="Collapsed"/></DataTrigger><DataTrigger Binding="{Binding Number}" Value="4"><Setter TargetName="EcBallTile" Property="Fill" Value="#F5F8EF"/><Setter TargetName="EcNumber" Property="Foreground" Value="#12780A"/></DataTrigger><DataTrigger Binding="{Binding Number}" Value="6"><Setter TargetName="EcBallTile" Property="Fill" Value="#F5F8EF"/><Setter TargetName="EcNumber" Property="Foreground" Value="#12780A"/></DataTrigger></DataTemplate.Triggers>`),
 tile('paNVMBallText',text(extra,15),'#026D09'),
 tile('paNVMBallNumberWithText',`<StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">${text('Number',14)}<Rectangle Width="2"/>${text(extra,13)}</StackPanel>`,'#026D09','',43)].join('\n');
}

let layout = fs.readFileSync(path.join(root, 'layout.xaml'), 'utf8');
layout = layout.replace('<!-- EC_FLAGS -->', flagTemplate());
layout = layout.replace('<!-- EC_EVENTS -->', '<!-- Event curtains use the overlay renderer. -->');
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
