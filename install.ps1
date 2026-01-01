# install.ps1 - One-command setup for claude-auto-agents template on Windows

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

Write-Host "=== Claude Auto-Agents Setup (Windows) ==="
Write-Host ""

# Check if this is being run as a plugin install or template clone
if (Test-Path ".claude-plugin") {
    Write-Host "Detected: Plugin mode"
} else {
    Write-Host "Detected: Template mode"
}

# Ensure hooks/lib directory exists
if (-not (Test-Path ".claude\hooks\lib")) {
    New-Item -ItemType Directory -Force -Path ".claude\hooks\lib" | Out-Null
}

# Initialize work directory with templates if empty
if (-not (Test-Path "work")) {
    New-Item -ItemType Directory -Force -Path "work" | Out-Null
}

if (-not (Test-Path "work\queue.md")) {
    Write-Host "Initializing work queue..."
    $QueueContent = @"
# Work Queue

## In Progress
<!-- Items currently being worked on -->

## Pending
<!-- Items waiting to be picked up -->
- [ ] **[SETUP-001]** Initial project setup
  - Priority: high
  - Agent: developer

## Blocked
<!-- Items that cannot proceed -->

## Completed
<!-- Moved here after completion -->
"@
    Set-Content -Path "work\queue.md" -Value $QueueContent -Encoding UTF8
}

if (-not (Test-Path "work\current.md")) {
    Write-Host "Creating current work tracker..."
    $CurrentContent = @"
# Current Work

No work in progress.

## Context
<!-- Active work context will be written here -->
"@
    Set-Content -Path "work\current.md" -Value $CurrentContent -Encoding UTF8
}

if (-not (Test-Path "work\history.md")) {
    Write-Host "Creating history log..."
    $HistoryContent = @"
# Work History

## Completed Items

| Date | ID | Summary | Agent | Iterations |
|------|----|---------|-------|------------|
"@
    Set-Content -Path "work\history.md" -Value $HistoryContent -Encoding UTF8
}

if (-not (Test-Path "work\blockers.md")) {
    Write-Host "Creating blockers log..."
    $BlockersContent = @"
# Blockers

## Active Blockers

| ID | Reason | Since | Resolution |
|----|--------|-------|------------|

## Resolved Blockers

| ID | Reason | Resolved | How |
|----|--------|----------|-----|
"@
    Set-Content -Path "work\blockers.md" -Value $BlockersContent -Encoding UTF8
}

# Create loop state file
if (-not (Test-Path ".claude\hooks\lib\.loop-state")) {
    Write-Host "Initializing loop state..."
    $LoopStateContent = @"
LOOP_ACTIVE=false
LOOP_ITERATION=0
LOOP_MAX_ITERATIONS=50
LOOP_PROMPT=""
LOOP_STARTED=""
"@
    # Note: Using Ascii to avoid BOM issues when sourced by bash
    Set-Content -Path ".claude\hooks\lib\.loop-state" -Value $LoopStateContent -Encoding Ascii
}

Write-Host ""
Write-Host "=== Setup Complete ==="
Write-Host ""
Write-Host "Available commands:"
Write-Host "  /loop [task]     - Start autonomous iteration"
Write-Host "  /stop            - Stop the loop"
Write-Host "  /status          - Check progress"
Write-Host "  /queue list      - View work queue"
Write-Host "  /spawn <agent>   - Launch specific agent"
Write-Host ""
Write-Host "Start with: /loop ""your task description"""
