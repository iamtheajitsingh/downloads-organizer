using System;
using System.IO;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Threading;
using System.Windows.Forms;

[assembly: System.Reflection.AssemblyVersion("1.0.0.0")]
[assembly: System.Reflection.AssemblyTitle("Downloads Organizer")]
class Organizer {
    static string Read(string name) {
        using (var reader = new StreamReader(typeof(Organizer).Assembly.GetManifestResourceStream(name)))
            return reader.ReadToEnd().Replace(". \"$PSScriptRoot\\Organizer.ps1\"", "");
    }

    [STAThread]
    static int Main(string[] args) {
        bool test = args.Length == 1 && args[0] == "--self-test";
        if (args.Length != 0 && !test) return 2;
        try {
            using (var space = RunspaceFactory.CreateRunspace())
            using (var shell = PowerShell.Create()) {
                space.ApartmentState = ApartmentState.STA;
                space.ThreadOptions = PSThreadOptions.UseCurrentThread;
                space.Open();
                shell.Runspace = space;
                string code = Read("Organizer.ps1") + "\nfunction ShowOrganizer {\n" + Read("App.ps1") + "\n}\n";
                code += test ? Read("Tests.ps1").Replace("& \"$PSScriptRoot\\App.ps1\"", "ShowOrganizer") : "ShowOrganizer";
                var output = shell.AddScript(code).Invoke();
                if (shell.HadErrors) throw new Exception(shell.Streams.Error[0].ToString());
                if (test && (output.Count == 0 || !output[output.Count-1].ToString().StartsWith("PASS"))) return 3;
            }
            return 0;
        } catch (Exception ex) {
            if (test) Console.Error.WriteLine(ex);
            else MessageBox.Show(ex.Message, "Downloads Organizer", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
