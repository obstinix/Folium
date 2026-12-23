param([string]$Out)
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,ReachFramework,System.Printing
$doc = New-Object System.Windows.Documents.FixedDocument
foreach ($n in 1..3) {
  $page = New-Object System.Windows.Documents.FixedPage; $page.Width = 816; $page.Height = 1056
  $t = New-Object System.Windows.Controls.TextBlock
  $t.Text = "Rubrium XPS sample page $n"; $t.FontSize = 32; $t.FontFamily = 'Georgia'
  [System.Windows.Documents.FixedPage]::SetLeft($t, 96); [System.Windows.Documents.FixedPage]::SetTop($t, 96)
  [void]$page.Children.Add($t)
  $r = New-Object System.Windows.Shapes.Rectangle; $r.Width = 300; $r.Height = 200; $r.Fill = [System.Windows.Media.Brushes]::SteelBlue
  [System.Windows.Documents.FixedPage]::SetLeft($r, 96); [System.Windows.Documents.FixedPage]::SetTop($r, 200)
  [void]$page.Children.Add($r)
  $page.Measure((New-Object System.Windows.Size 816,1056)); $page.Arrange((New-Object System.Windows.Rect 0,0,816,1056)); $page.UpdateLayout()
  $pc = New-Object System.Windows.Documents.PageContent; ([System.Windows.Markup.IAddChild]$pc).AddChild($page); [void]$doc.Pages.Add($pc)
}
if (Test-Path $Out) { Remove-Item $Out }
$x = New-Object System.Windows.Xps.Packaging.XpsDocument $Out,'ReadWrite'
[System.Windows.Xps.Packaging.XpsDocument]::CreateXpsDocumentWriter($x).Write($doc); $x.Close()
