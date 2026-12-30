'use strict';

// Original vector geometry. Team aliases include the native RSA HUD name.
function star(cx, cy, outer, inner, points = 5) {
    const vertices = [];
    for (let i = 0; i < points * 2; i++) {
        const angle = -Math.PI / 2 + i * Math.PI / points;
        const radius = i % 2 === 0 ? outer : inner;
        vertices.push(`${(cx + Math.cos(angle) * radius).toFixed(2)},${(cy + Math.sin(angle) * radius).toFixed(2)}`);
    }
    return `M${vertices.join(' L')} Z`;
}

const rectangle = (x, y, w, h, colour) => `<Rectangle Canvas.Left="${x}" Canvas.Top="${y}" Width="${w}" Height="${h}" Fill="${colour}" />`;
const starShape = (x, y, size, colour, points = 5) => `<Path Data="${star(x, y, size, size * 0.42, points)}" Fill="${colour}" />`;
const unionJack = `${rectangle(0, 0, 48, 29, '#082F72')}<Path Data="M0,0 L48,29 M0,29 L48,0" Stroke="White" StrokeThickness="8" /><Path Data="M0,0 L48,29 M0,29 L48,0" Stroke="#D82035" StrokeThickness="3" /><Path Data="M24,0 V29 M0,14.5 H48" Stroke="White" StrokeThickness="12" /><Path Data="M24,0 V29 M0,14.5 H48" Stroke="#D82035" StrokeThickness="6" />`;
const stars = [[72, 16], [60, 29], [84, 27], [72, 45]];
const nzStars = stars.map(([x, y]) => `<Path Data="${star(x, y, 4.6, 1.9)}" Fill="#D82035" Stroke="White" StrokeThickness="0.7" />`).join('');
const ausStars = stars.map(([x, y]) => starShape(x, y, 4, 'White', 7)).join('') + starShape(24, 44, 7, 'White', 7) + starShape(80, 36, 2.5, 'White');
const spokes = Array.from({ length: 24 }, (_, i) => {
    const a = i * Math.PI / 12;
    return `<Path Data="M48,29 L${(48 + Math.cos(a) * 7).toFixed(2)},${(29 + Math.sin(a) * 7).toFixed(2)}" Stroke="#12347B" StrokeThickness="0.6" />`;
}).join('');
const flags = [
    ['Pakistan', ['PAK', 'Pak', 'Pakistan'], '#005222', `${rectangle(0, 0, 24, 58, 'White')}<Ellipse Canvas.Left="41" Canvas.Top="10" Width="35" Height="35" Fill="White" /><Ellipse Canvas.Left="48" Canvas.Top="6" Width="33" Height="33" Fill="#005222" />${starShape(72, 18, 7.5, 'White')}`],
    ['NewZealand', ['NZ', 'NZL', 'Nzl', 'New Zealand', 'NEW ZEALAND'], '#082F72', unionJack + nzStars],
    ['Australia', ['AUS', 'Aus', 'Australia', 'AUSTRALIA'], '#082F72', unionJack + ausStars],
    ['India', ['IND', 'Ind', 'India', 'INDIA'], 'White', `${rectangle(0, 0, 96, 19.33, '#FF9933')}${rectangle(0, 38.67, 96, 19.33, '#138808')}<Ellipse Canvas.Left="41" Canvas.Top="22" Width="14" Height="14" Stroke="#12347B" StrokeThickness="1" />${spokes}`],
    ['England', ['ENG', 'Eng', 'England', 'ENGLAND'], 'White', `${rectangle(40, 0, 16, 58, '#CE1124')}${rectangle(0, 22, 96, 14, '#CE1124')}`],
    ['Bangladesh', ['BAN', 'BANG', 'BDESH', 'Bangladesh', 'BANGLADESH'], '#006A4E', '<Ellipse Canvas.Left="29" Canvas.Top="12" Width="34" Height="34" Fill="#F42A41" />'],
    ['SouthAfrica', ['RSA', 'SA', 'SAF', 'ZAF', 'South Africa', 'SOUTH AFRICA'], '#007749', `${rectangle(0, 0, 96, 20, '#DE3831')}${rectangle(0, 38, 96, 20, '#002395')}<Path Data="M0,0 L43,24 H96 V34 H43 L0,58" Fill="#007749" Stroke="White" StrokeThickness="6" /><Path Data="M0,0 L34,29 L0,58 Z" Fill="#FFB81C" /><Path Data="M0,8 L25,29 L0,50 Z" Fill="Black" />${rectangle(42, 24, 54, 10, '#007749')}`],
    // The 2025 cricket team used the black/red/green tricolour.
    ['Afghanistan', ['AFG', 'Afg', 'Afghanistan', 'AFGHANISTAN'], '#D32030', `${rectangle(0, 0, 32, 58, 'Black')}${rectangle(64, 0, 32, 58, '#007A36')}<Ellipse Canvas.Left="38" Canvas.Top="12" Width="20" Height="34" Stroke="White" StrokeThickness="1.1" /><Path Data="M40,38 H56 M41,34 H55 M43,31 V24 Q48,16 53,24 V31 M40,21 V36 M56,21 V36 M42,40 L48,44 L54,40" Stroke="White" StrokeThickness="1.4" />`]
];

function flagTemplate() {
    const art = flags.map(([name, , colour, shapes]) => `<Canvas x:Name="EcCT${name}" Width="96" Height="58" Background="${colour}" Visibility="Collapsed">${shapes}</Canvas>`).join('\n');
    const triggers = flags.flatMap(([name, aliases]) => aliases.map(alias => `<DataTrigger Binding="{Binding ShortName}" Value="${alias}"><Setter TargetName="EcCTNativeLogo" Property="Visibility" Value="Collapsed" /><Setter TargetName="EcCT${name}" Property="Visibility" Value="Visible" /></DataTrigger>`)).join('\n');
    return `<DataTemplate x:Key="EcCTFlag"><Grid Width="96" Height="58" ClipToBounds="True"><Image x:Name="EcCTNativeLogo" Source="{Binding LogoSm}" Stretch="Uniform" />${art}</Grid><DataTemplate.Triggers>${triggers}</DataTemplate.Triggers></DataTemplate>`;
}

module.exports = { flagTemplate, flags };
