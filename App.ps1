param([string]$Root, [switch]$SmokeTest)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Organizer.ps1"
Add-Type -AssemblyName System.Windows.Forms
[Windows.Forms.Application]::EnableVisualStyles()
if (!$Root) {
    if ($SmokeTest) { throw 'Provide an isolated test folder' }
    $Root = (New-Object -ComObject Shell.Application).Namespace('shell:Downloads').Self.Path
}
if (!$Root -or ![IO.Directory]::Exists($Root)) { throw 'Downloads folder unavailable' }
$Root = [IO.Path]::GetFullPath($Root)
$form = New-Object Windows.Forms.Form
$form.Text = 'Downloads Organizer'
$form.Size = New-Object Drawing.Size(980,620)
$form.MinimumSize = New-Object Drawing.Size(720,400)
$form.StartPosition = 'CenterScreen'
$form.Font = New-Object Drawing.Font('Segoe UI',10)
$header = New-Object Windows.Forms.Label
$header.SetBounds(16,14,930,32)
$header.Anchor = 'Top,Left,Right'
$header.AutoEllipsis = $true
$header.Text = "Top-level files in $Root"
$grid = New-Object Windows.Forms.DataGridView
$grid.SetBounds(16,52,930,445)
$grid.Anchor = 'Top,Bottom,Left,Right'
$grid.ReadOnly = $true
$grid.AllowUserToAddRows = $false
$grid.AllowUserToDeleteRows = $false
$grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = 'Fill'
$grid.AutoSizeRowsMode = 'AllCells'
$grid.DefaultCellStyle.WrapMode = 'True'
$grid.BackgroundColor = 'White'
foreach ($column in 'Source','Destination','Status') { [void]$grid.Columns.Add($column,$column) }
$summary = New-Object Windows.Forms.Label
$summary.SetBounds(16,510,610,60)
$summary.Anchor = 'Bottom,Left,Right'
$refresh = New-Object Windows.Forms.Button
$refresh.Text = 'Refresh preview'
$refresh.SetBounds(650,518,145,40)
$refresh.Anchor = 'Bottom,Right'
$start = New-Object Windows.Forms.Button
$start.Text = 'Organize'
$start.SetBounds(805,518,141,40)
$start.Anchor = 'Bottom,Right'
$start.BackColor = 'MidnightBlue'
$start.ForeColor = 'White'
$form.Controls.AddRange(@($header,$grid,$summary,$refresh,$start))
function Show-Plan {
    $grid.Rows.Clear()
    $counts = @{Ready=0; Moved=0; Skipped=0; Error=0}
    foreach ($row in $script:plan) {
        [void]$grid.Rows.Add([object[]]@($row.Source,$row.Destination,$row.Status))
        $counts[$row.Status.Split(' ')[0]]++
    }
    $summary.Text = "$($counts.Ready) ready   $($counts.Moved) moved   $($counts.Skipped) skipped   $($counts.Error) errors"
    $start.Enabled = $counts.Ready -gt 0
}
function Update-Preview {
    $start.Enabled = $false
    try {
        $script:plan = @(Get-Plan $Root)
        Show-Plan
    } catch { $grid.Rows.Clear(); $summary.Text = $_.Exception.Message; if ($SmokeTest) { throw } }
}
$refresh.Add_Click({ Update-Preview })
$start.Add_Click({
    $start.Enabled = $false
    Invoke-Plan $Root $script:plan
    Show-Plan
})
Update-Preview
if ($SmokeTest) {
    if (!$start.Enabled -or !$grid.Rows.Count) { throw 'Preview failed' }
    Write-Output $summary.Text
} else { [void]$form.ShowDialog() }
$form.Dispose()
