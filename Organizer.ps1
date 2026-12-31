function Get-Category([string]$Name) {
    $extension = [IO.Path]::GetExtension($Name).TrimStart('.').ToLowerInvariant()
    if (!$extension) { return 'No extension' }
    $types = [ordered]@{
        Images = 'jpg jpeg png gif bmp webp svg tif tiff heic avif ico raw'
        Documents = 'pdf doc docx txt rtf odt md epub ppt pptx odp'
        Spreadsheets = 'csv xls xlsx ods tsv'
        Videos = 'mp4 mkv avi mov wmv webm m4v flv'
        Audio = 'mp3 wav flac m4a aac ogg wma opus'
        Archives = 'zip rar 7z gz tar bz2 xz tgz iso'
        Installers = 'exe msi msix appx msu'
        Code = 'py js ts html css java c cpp cs h ps1 bat cmd sh sql json xml yaml yml'
        Fonts = 'ttf otf woff woff2'
        Partial = 'part crdownload partial download tmp'
    }
    foreach ($key in $types.Keys) {
        if ($extension -in ($types[$key] -split ' ')) { return $key }
    }
    return 'Other'
}

function Get-Plan([string]$Root) {
    $reserved = @{}
    foreach ($file in (Get-ChildItem -LiteralPath $Root -File -Force -ErrorAction Stop | Sort-Object Name)) {
        $category = Get-Category $file.Name
        $folder = [IO.Path]::Combine($Root, $category)
        $name = $file.Name
        $status = 'Ready'
        try {
            if ($file.FullName -eq [Diagnostics.Process]::GetCurrentProcess().MainModule.FileName) { $status = 'Skipped - running application' } elseif ($category -eq 'Partial') { $status = 'Skipped - temporary download' }
            elseif ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) { $status = 'Skipped - link or cloud placeholder' }
            elseif ($file.Attributes -band [IO.FileAttributes]::System) { $status = 'Skipped - system file' }
            else {
                if (Test-Path -LiteralPath $folder -ErrorAction Stop) {
                    Assert-PlainFolder $folder
                }
                $i = 1
                while ($true) {
                    $target = [IO.Path]::Combine($folder, $name)
                    if (!$reserved.ContainsKey($target) -and !(Test-Path -LiteralPath $target -ErrorAction Stop)) { break }
                    $name = '{0} ({1}){2}' -f $file.BaseName, $i, $file.Extension
                    $i++
                }
                $reserved[$target] = $true
            }
        } catch { $status = 'Error - ' + $_.Exception.Message }
        [pscustomobject]@{
            Source = $file.Name
            Destination = if ($status -eq 'Ready') { "$category\$name" } else { '' }
            Status = $status
            Size = $file.Length
            Modified = $file.LastWriteTimeUtc
        }
    }
}

function Assert-PlainFolder([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if (!$item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Destination is blocked by a file or link at $Path"
    }
}

function Invoke-Plan([string]$Root, [object[]]$Plan) {
    foreach ($row in $Plan) {
        if ($row.Status -ne 'Ready') { continue }
        try {
            $source = [IO.Path]::Combine($Root, $row.Source)
            $target = [IO.Path]::Combine($Root, $row.Destination)
            $file = Get-Item -LiteralPath $source -Force -ErrorAction Stop
            if ($file.PSIsContainer -or ($file.Attributes -band 1028) -or
                $file.Length -ne $row.Size -or $file.LastWriteTimeUtc -ne $row.Modified) {
                throw 'File changed since preview. Refresh and try again.'
            }
            $folder = [IO.Path]::GetDirectoryName($target)
            [void][IO.Directory]::CreateDirectory($folder)
            Assert-PlainFolder $folder
            [IO.File]::Move($source, $target)
            $row.Status = 'Moved'
        } catch { $row.Status = 'Error - ' + $_.Exception.Message }
    }
}
