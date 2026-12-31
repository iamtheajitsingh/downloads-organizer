$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Organizer.ps1"
$dir = [IO.Directory]::CreateDirectory([IO.Path]::Combine([IO.Path]::GetTempPath(),[guid]::NewGuid().ToString())).FullName
function Put($relative,$value) { [IO.File]::WriteAllText([IO.Path]::Combine($dir,$relative),$value) }
function Check($condition,$message) { if (!$condition) { throw $message } }
try {
    [void][IO.Directory]::CreateDirectory("$dir\Documents")
    Put 'Documents\a.pdf' old
    Put 'Documents\a (1).pdf' older
    Put 'Documents\nested.jpg' nested
    foreach ($name in 'a.pdf','a (2).pdf','x.JPG','x.weird','README','x.zip','x.part','Audio','x.mp3','gone.txt','late.csv','changed.txt') { Put $name $name }
    & "$PSScriptRoot\App.ps1" -Root $dir -SmokeTest
    $plan = @(Get-Plan $dir)
    Check ($plan.Count -eq 12 -and !(Test-Path "$dir\Images")) 'Preview'
    [IO.File]::Delete("$dir\gone.txt")
    Put changed.txt different
    [void][IO.Directory]::CreateDirectory("$dir\Spreadsheets")
    Put 'Spreadsheets\late.csv' preserve
    Invoke-Plan $dir $plan
    foreach ($relative in 'Images\x.JPG','Other\x.weird','No extension\README','No extension\Audio','Archives\x.zip','Documents\nested.jpg','x.part','x.mp3','changed.txt','late.csv','Documents\a (2).pdf','Documents\a (3).pdf') {
        Check ([IO.File]::Exists("$dir\$relative")) $relative
    }
    foreach ($pair in @(@('Documents\a.pdf','old'),@('Documents\a (1).pdf','older'),@('Spreadsheets\late.csv','preserve'))) {
        Check ([IO.File]::ReadAllText("$dir\$($pair[0])") -eq $pair[1]) 'Overwrite'
    }
    Check (@($plan | Where-Object Status -like 'Error*').Count -eq 4) 'Errors'
    Check (@($plan | Where-Object Status -eq Moved).Count -eq 7) 'Moves'
    'PASS - isolated preview, mixed types, collisions, skips and errors'
} finally { [IO.Directory]::Delete($dir,$true) }
