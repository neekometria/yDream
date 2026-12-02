param([string]$Cmd, [int]$X = 0, [int]$Y = 0, [string]$Text = "")
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class MC {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetWindowThreadProcessId(IntPtr h, IntPtr pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(IntPtr a, IntPtr b, bool f);
  [DllImport("kernel32.dll")] public static extern IntPtr GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, UIntPtr e);
  public struct RECT { public int L, T, R, B; }
  public struct POINT { public int X, Y; }
}
"@
$script:h = (Get-Process javaw).MainWindowHandle
function Focus {
  if ([MC]::GetForegroundWindow() -eq $script:h) { return }
  $fg = [MC]::GetForegroundWindow()
  $tid = [MC]::GetCurrentThreadId()
  $ftid = [MC]::GetWindowThreadProcessId($fg, [IntPtr]::Zero)
  [MC]::AttachThreadInput($tid, $ftid, $true) | Out-Null
  [MC]::SetForegroundWindow($script:h) | Out-Null
  [MC]::AttachThreadInput($tid, $ftid, $false) | Out-Null
  Start-Sleep -Milliseconds 400
}
switch ($Cmd) {
  "click" {
    Focus
    $r = New-Object MC+RECT; [MC]::GetClientRect($script:h, [ref]$r) | Out-Null
    $pt = New-Object MC+POINT; [MC]::ClientToScreen($script:h, [ref]$pt) | Out-Null
    [MC]::SetCursorPos($pt.X + [int]($r.R * $X / 100), $pt.Y + [int]($r.B * $Y / 100)) | Out-Null
    Start-Sleep -Milliseconds 350
    [MC]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 120
    [MC]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 700
    "clicked $X% $Y%"
  }
  "key"   { Focus; [System.Windows.Forms.SendKeys]::SendWait($Text); Start-Sleep -Milliseconds 500; "key $Text" }
  "chat"  { Focus; [System.Windows.Forms.SendKeys]::SendWait("t"); Start-Sleep -Milliseconds 500; [System.Windows.Forms.SendKeys]::SendWait($Text); Start-Sleep -Milliseconds 400; [System.Windows.Forms.SendKeys]::SendWait("{ENTER}"); Start-Sleep -Milliseconds 900; "chat $Text" }
  "shot"  {
    Focus
    [System.Windows.Forms.SendKeys]::SendWait("{F2}")
    Start-Sleep -Seconds 3
    (Get-ChildItem "C:\Users\Rai\AppData\Roaming\FreesmLauncher\instances\DeepAi-Instance\minecraft\screenshots" -Filter *.png | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
  }
}