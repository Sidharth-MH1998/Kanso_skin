param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('Sleep','Lock','Restart','Shutdown')]
    [string]$Action
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$mutex = [Threading.Mutex]::new($false,'Local\KansoPowerConfirmation')
if (!$mutex.WaitOne(0)) { $mutex.Dispose(); exit }
try {
    $message = switch ($Action) {
        'Sleep' { 'Put this PC to sleep?' }
        'Lock' { 'Lock this PC now?' }
        'Restart' { 'Restart this PC? Save your open work before continuing.' }
        'Shutdown' { 'Shut down this PC? Save your open work before continuing.' }
    }
    $owner = New-Object System.Windows.Forms.Form
    $owner.Size = New-Object System.Drawing.Size(1,1)
    $owner.StartPosition = 'CenterScreen'
    $owner.ShowInTaskbar = $false
    $owner.Opacity = 0
    $owner.TopMost = $true
    try {
        $owner.Show()
        $answer = [Windows.Forms.MessageBox]::Show(
            $owner, $message, 'Kanso - Confirm action',
            [Windows.Forms.MessageBoxButtons]::YesNo,
            [Windows.Forms.MessageBoxIcon]::Question,
            [Windows.Forms.MessageBoxDefaultButton]::Button2
        )
    } finally { $owner.Dispose() }
    if ($answer -ne [Windows.Forms.DialogResult]::Yes) { exit }

    switch ($Action) {
        'Sleep' {
            Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public static class KansoSleep {
    [DllImport("powrprof.dll", SetLastError=true)]
    [return: MarshalAs(UnmanagedType.U1)]
    public static extern bool SetSuspendState(
        [MarshalAs(UnmanagedType.U1)] bool hibernate,
        [MarshalAs(UnmanagedType.U1)] bool forceCritical,
        [MarshalAs(UnmanagedType.U1)] bool disableWakeEvent);
}
"@
            if (![KansoSleep]::SetSuspendState($false,$false,$false)) {
                [Windows.Forms.MessageBox]::Show('Windows could not enter sleep mode.','Kanso')
            }
        }
        'Lock' {
            Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public static class KansoLock {
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool LockWorkStation();
}
"@
            if (![KansoLock]::LockWorkStation()) {
                [Windows.Forms.MessageBox]::Show('Windows could not lock the PC.','Kanso')
            }
        }
        'Restart' {
            & "$env:SystemRoot\System32\shutdown.exe" /r /t 0
        }
        'Shutdown' {
            & "$env:SystemRoot\System32\shutdown.exe" /s /t 0
        }
    }
} finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}


