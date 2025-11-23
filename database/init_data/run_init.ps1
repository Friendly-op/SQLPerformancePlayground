# ============================================
# PowerShell Script: run_init.ps1
# Purpose: Execute 00_init_all.sql using sqlcmd
# ============================================

Write-Host "----------------------------------------"
Write-Host " SQL PERFORMANCE PLAYGROUND - INIT DATA "
Write-Host "----------------------------------------"

$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "Working Directory: $ScriptPath"

Set-Location $ScriptPath

sqlcmd -S localhost -d SqlPerformancePlayground -i "00_init_all.sql"

Write-Host ""
Write-Host "✔ ALL SEED SCRIPTS COMPLETED"
Write-Host "----------------------------------------"
