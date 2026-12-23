# Shows a text box and saves everything typed in it. Usage: sink.ps1 FILE
param([string]$Path)
Add-Type -AssemblyName System.Windows.Forms
$form = New-Object System.Windows.Forms.Form
$form.Text = 'sink'; $form.TopMost = $true; $form.Width = 600; $form.Height = 300; $form.StartPosition = 'Manual'
$box = New-Object System.Windows.Forms.TextBox
$box.Multiline = $true; $box.AcceptsReturn = $true; $box.Dock = 'Fill'
$box.Add_TextChanged({ [IO.File]::WriteAllText($Path, $box.Text) })
$form.Controls.Add($box)
$form.Add_Shown({ $form.Activate(); $box.Focus(); [IO.File]::WriteAllText("$Path.ready", [System.Windows.Forms.InputLanguage]::CurrentInputLanguage.LayoutName) })
[System.Windows.Forms.Application]::Run($form)
