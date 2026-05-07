# ============================================================
# schedule-weekly.ps1 — Register Windows Task Scheduler job
# Run ONCE as Administrator
# ============================================================

$action  = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-WindowStyle Hidden -File `"C:\Users\Admin\Applications\neusaathrms\dev-scripts\weekly-refresh.ps1`""

$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At "08:00AM"

$settings = New-ScheduledTaskSettingsSet `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 5) `
    -RunOnlyIfNetworkAvailable $false

Register-ScheduledTask `
    -TaskName    "HRMS CLAUDE.md Weekly Refresh" `
    -Action      $action `
    -Trigger     $trigger `
    -Settings    $settings `
    -RunLevel    Highest `
    -Force

Write-Host "Weekly refresh scheduled for every Monday 8:00 AM" -ForegroundColor Green
