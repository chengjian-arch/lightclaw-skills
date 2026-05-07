# ==============================================================================
# CVM Doctor Quick Scan (Windows PowerShell)
# ==============================================================================
# Purpose: Fast triage to identify which components need deep analysis
# Duration: ~3 seconds
# Checks: CPU queue, Memory swap, Disk I/O wait, Network drops
# Output: Structured text (parseable by AI)
# ==============================================================================

$ErrorActionPreference = "SilentlyContinue"

$OS = "Windows"
$TIMESTAMP = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

Write-Output "=== CVM QUICK HEALTH CHECK ==="
Write-Output "Platform: $OS"
Write-Output "Timestamp: $TIMESTAMP"
Write-Output ""

# ==============================================================================
# Check 1: CPU Queue Saturation
# ==============================================================================
Write-Output "--- CPU CHECK ---"

$CPU_CORES = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
$RUN_QUEUE = (Get-Counter '\System\Processor Queue Length' -ErrorAction SilentlyContinue).CounterSamples[0].CookedValue

if ($null -eq $RUN_QUEUE) { $RUN_QUEUE = 0 }

Write-Output "CPU Cores: $CPU_CORES"
Write-Output "Run Queue: $RUN_QUEUE"

if ($RUN_QUEUE -gt ($CPU_CORES * 2)) {
    Write-Output "Status: CRITICAL"
    Write-Output "Reason: Run queue ($RUN_QUEUE) > 2x cores ($CPU_CORES)"
} elseif ($RUN_QUEUE -gt $CPU_CORES) {
    Write-Output "Status: WARNING"
    Write-Output "Reason: Run queue ($RUN_QUEUE) > cores ($CPU_CORES)"
} else {
    Write-Output "Status: OK"
}
Write-Output ""

# ==============================================================================
# Check 2: Memory Swap Saturation (Page File)
# ==============================================================================
Write-Output "--- MEMORY CHECK ---"

$PageFile = Get-CimInstance Win32_PageFileUsage -ErrorAction SilentlyContinue
if ($null -ne $PageFile) {
    $SWAP_USED = [Math]::Round($PageFile.CurrentUsage)
} else {
    $SWAP_USED = 0
}

Write-Output "Swap Used: ${SWAP_USED}MB"

if ($SWAP_USED -ge 1000) {
    Write-Output "Status: CRITICAL"
    Write-Output "Reason: Swap usage >= 1000MB indicates severe memory pressure"
} elseif ($SWAP_USED -ge 100) {
    Write-Output "Status: WARNING"
    Write-Output "Reason: Swap usage >= 100MB indicates memory pressure"
} else {
    Write-Output "Status: OK"
}
Write-Output ""

# ==============================================================================
# Check 3: Disk I/O Wait (Disk Queue Length)
# ==============================================================================
Write-Output "--- DISK CHECK ---"

$DiskQueue = (Get-Counter '\PhysicalDisk(_Total)\Avg. Disk Queue Length' -ErrorAction SilentlyContinue).CounterSamples[0].CookedValue

if ($null -eq $DiskQueue) { $DiskQueue = 0 }

# Convert queue length to approximate I/O wait percentage
$IO_WAIT = [Math]::Round($DiskQueue * 10, 1)

Write-Output "I/O Wait: ${IO_WAIT}%"

if ($IO_WAIT -ge 30) {
    Write-Output "Status: CRITICAL"
    Write-Output "Reason: I/O wait >= 30%"
} elseif ($IO_WAIT -ge 10) {
    Write-Output "Status: WARNING"
    Write-Output "Reason: I/O wait >= 10%"
} else {
    Write-Output "Status: OK"
}
Write-Output ""

# ==============================================================================
# Check 4: Network Packet Drops
# ==============================================================================
Write-Output "--- NETWORK CHECK ---"

$adapters = Get-NetAdapterStatistics -ErrorAction SilentlyContinue

if ($null -ne $adapters) {
    $RX_DROPS = ($adapters | Measure-Object ReceivedDiscardedPackets -Sum).Sum
    $TX_DROPS = ($adapters | Measure-Object OutboundDiscardedPackets -Sum).Sum
    
    if ($null -eq $RX_DROPS) { $RX_DROPS = 0 }
    if ($null -eq $TX_DROPS) { $TX_DROPS = 0 }
} else {
    $RX_DROPS = 0
    $TX_DROPS = 0
}

$TOTAL_DROPS = $RX_DROPS + $TX_DROPS

Write-Output "RX Drops: $RX_DROPS"
Write-Output "TX Drops: $TX_DROPS"
Write-Output "Total Drops: $TOTAL_DROPS"

if ($TOTAL_DROPS -ge 1000) {
    Write-Output "Status: CRITICAL"
    Write-Output "Reason: Total drops >= 1000"
} elseif ($TOTAL_DROPS -ge 100) {
    Write-Output "Status: WARNING"
    Write-Output "Reason: Total drops >= 100"
} else {
    Write-Output "Status: OK"
}

Write-Output ""
Write-Output "=== QUICK CHECK COMPLETE ==="
