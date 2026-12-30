# Draw at full 896x96 resolution, then split into SDK-sized halves.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$names=@('four','six','wicket','noball','wide','freehit')
$labels=@('FOUR','SIX','WICKET','NO BALL','WIDE','FREE HIT')
for($i=0;$i -lt $labels.Count;$i++) {
 $bmp=[Drawing.Bitmap]::new(896,96,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
 $g=[Drawing.Graphics]::FromImage($bmp)
 $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
 $g.ScaleTransform([single](896/512),[single](96/128))
 $rect=[Drawing.Rectangle]::new(0,0,512,128)
 $bg=[Drawing.Drawing2D.LinearGradientBrush]::new($rect,[Drawing.Color]::FromArgb(169,175,177),[Drawing.Color]::FromArgb(226,229,228),[single]90)
 $g.FillRectangle($bg,$rect)
 $pale=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(35,255,255,255))
 $points=[Drawing.Point[]]@([Drawing.Point]::new(0,128),[Drawing.Point]::new(155,0),[Drawing.Point]::new(275,0),[Drawing.Point]::new(120,128))
 $g.FillPolygon($pale,$points)
 $dot=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(100,255,255,255))
 for($row=0;$row -lt 5;$row++){for($col=0;$col -lt 17;$col++){$g.FillEllipse($dot,[single](285+$col*13),[single](75+$row*12),[single]3,[single]3)}}
 $letters=[Drawing.Drawing2D.GraphicsPath]::new();$font=[Drawing.FontFamily]::new('Arial')
 $letters.AddString($labels[$i],$font,3,[single]68,[Drawing.PointF]::new(0,0),[Drawing.StringFormat]::GenericTypographic)
 $bounds=$letters.GetBounds();$scale=[Math]::Min(1,440/$bounds.Width)
 $m=[Drawing.Drawing2D.Matrix]::new();$m.Translate(-$bounds.X,-$bounds.Y,[Drawing.Drawing2D.MatrixOrder]::Append);$m.Scale([single]$scale,[single]1.5,[Drawing.Drawing2D.MatrixOrder]::Append);$m.Translate([single]((512-$bounds.Width*$scale)/2),[single]((128-$bounds.Height*1.5)/2),[Drawing.Drawing2D.MatrixOrder]::Append);$letters.Transform($m)
 $outline=[Drawing.Pen]::new([Drawing.Color]::FromArgb(235,255,255,255),[single]7);$outline.LineJoin=[Drawing.Drawing2D.LineJoin]::Round
 $ink=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#11883D'))
 $g.DrawPath($outline,$letters);$g.FillPath($ink,$letters)
 foreach($half in @('left','right')) {
  $x=0;if($half -eq 'right'){$x=448}
  $part=$bmp.Clone([Drawing.Rectangle]::new($x,0,448,96),[Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $part.Save((Join-Path $PSScriptRoot ('data/'+$names[$i]+'-'+$half+'.png')),[Drawing.Imaging.ImageFormat]::Png)
  $part.Dispose()
 }
 $ink.Dispose();$outline.Dispose();$m.Dispose();$font.Dispose();$letters.Dispose();$dot.Dispose();$pale.Dispose();$bg.Dispose();$g.Dispose();$bmp.Dispose()
}
