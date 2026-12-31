# Downloads Organizer

Windows 10/11 with built-in Windows PowerShell 5.1 and Windows Forms. No additional packages required.

1. Extract or clone into a folder outside Downloads. Keep all files together.
2. Double-click Start.cmd. It uses a process-only execution policy bypass, so review the scripts first.
3. Verify the Downloads path and proposed moves. Refresh preview rescans. Close to cancel.
4. Click Organize to move all Ready files immediately. Review totals and individual errors. Refresh to retry. There is no automatic undo.

Only top-level files are scanned. The final extension determines the category, ignoring case. Unknown types go to Other and extensionless files to No extension. Customize Get-Category in Organizer.ps1. System files, links, cloud reparse points and common incomplete downloads are skipped. Wait for downloads to finish first.

Existing names receive numbered suffixes like report (1).pdf. New collisions after preview fail safely. Missing files, changed size or timestamp, blocked folders and access errors are reported individually. Successful moves remain in place.

## Testing

Run from PowerShell in this directory. Tests initialize the preview and check moves in a unique temporary folder that is removed afterward.

    powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\Tests.ps1

To try the interface with an existing sample folder run

    powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\App.ps1 -Root "C:\Samples"

## Single-file Windows app

Download DownloadsOrganizer.exe from [Releases](https://github.com/iamtheajitsingh/downloads-organizer/releases/latest) and double-click it. No setup or companion files are needed. The unsigned executable hosts the embedded scripts using Windows PowerShell 5.1 and .NET Framework included in standard Windows 10/11 installations. The running executable stays in place.

To rebuild and run the embedded isolated tests on 64-bit Windows, use Windows PowerShell from this folder.

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build.ps1

The executable also accepts --self-test and returns exit code zero on success.
