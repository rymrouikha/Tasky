
# Tasky development launcher
# To run the app, execute the command '.\run.ps1' in the project directory
# and give the usual parameters (ex: -d for device)

$ErrorActionPreference = "Stop"

# Ensure the script runs from the project root
Set-Location $PSScriptRoot

# Check Supabase configuration
if (-not (Test-Path "supabase.env.json")) {
    Write-Host "Missing supabase.env.json!" -ForegroundColor Red
    Write-Host "Copy supabase.env.example.json to supabase.env.json and configure it."
    exit 1
}

# Run Flutter
flutter run --dart-define-from-file=supabase.env.json @args
