#!/usr/bin/env bash
# ==============================================================================
# CVM Doctor Quick Scan
# ==============================================================================
# Purpose: Fast triage to identify which components need deep analysis
# Duration: ~3 seconds
# Checks: CPU queue, Memory swap, Disk I/O wait, Network drops
# Output: Structured text (parseable by AI)
# ==============================================================================

set -uo pipefail

OS=$(uname -s 2>/dev/null || echo "Unknown")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u)

echo "=== CVM QUICK HEALTH CHECK ==="
echo "Platform: $OS"
echo "Timestamp: $TIMESTAMP"
echo ""

# ==============================================================================
# Check 1: CPU Queue Saturation
# ==============================================================================
echo "--- CPU CHECK ---"
case "$OS" in
  Linux)
    CPU_CORES=$(nproc 2>/dev/null || echo "1")
    RUN_QUEUE=$(vmstat 1 2 2>/dev/null | tail -1 | awk '{print $1}' || echo "0")
    echo "CPU Cores: $CPU_CORES"
    echo "Run Queue: $RUN_QUEUE"
    
    if [ "$RUN_QUEUE" -gt "$((CPU_CORES * 2))" ]; then
      echo "Status: CRITICAL"
      echo "Reason: Run queue ($RUN_QUEUE) > 2x cores ($CPU_CORES)"
    elif [ "$RUN_QUEUE" -gt "$CPU_CORES" ]; then
      echo "Status: WARNING"
      echo "Reason: Run queue ($RUN_QUEUE) > cores ($CPU_CORES)"
    else
      echo "Status: OK"
    fi
    ;;
  Darwin)
    CPU_CORES=$(sysctl -n hw.ncpu 2>/dev/null || echo "1")
    RUN_QUEUE=$(sysctl -n vm.loadavg 2>/dev/null | awk '{print int($2)}' || echo "0")
    echo "CPU Cores: $CPU_CORES"
    echo "Run Queue: $RUN_QUEUE"
    
    if [ "$RUN_QUEUE" -gt "$((CPU_CORES * 2))" ]; then
      echo "Status: CRITICAL"
      echo "Reason: Run queue ($RUN_QUEUE) > 2x cores ($CPU_CORES)"
    elif [ "$RUN_QUEUE" -gt "$CPU_CORES" ]; then
      echo "Status: WARNING"
      echo "Reason: Run queue ($RUN_QUEUE) > cores ($CPU_CORES)"
    else
      echo "Status: OK"
    fi
    ;;
  *)
    echo "Status: SKIP"
    echo "Reason: OS '$OS' not supported"
    ;;
esac
echo ""

# ==============================================================================
# Check 2: Memory Swap Saturation
# ==============================================================================
echo "--- MEMORY CHECK ---"
case "$OS" in
  Linux)
    SWAP_USED=$(free -m 2>/dev/null | awk '/Swap:/ {print $3}' || echo "0")
    echo "Swap Used: ${SWAP_USED}MB"
    
    if [ "$SWAP_USED" -ge 1000 ]; then
      echo "Status: CRITICAL"
      echo "Reason: Swap usage >= 1000MB indicates severe memory pressure"
    elif [ "$SWAP_USED" -ge 100 ]; then
      echo "Status: WARNING"
      echo "Reason: Swap usage >= 100MB indicates memory pressure"
    else
      echo "Status: OK"
    fi
    ;;
  Darwin)
    # macOS swap usage extraction (handles both "123.45M" and "1.2G" formats)
    SWAP_USED_RAW=$(sysctl vm.swapusage 2>/dev/null | awk -F'[= ]' '{for(i=1;i<=NF;i++) if($i~/used/) print $(i+2)}' || echo "0M")
    
    # Convert to MB if in GB format
    if [[ "$SWAP_USED_RAW" =~ ([0-9.]+)G ]]; then
      SWAP_USED=$(echo "${BASH_REMATCH[1]} * 1024" | bc 2>/dev/null | awk '{print int($1)}' || echo "0")
    else
      SWAP_USED=$(echo "$SWAP_USED_RAW" | sed 's/M//' | awk '{print int($1)}' || echo "0")
    fi
    
    echo "Swap Used: ${SWAP_USED}MB"
    
    if [ "$SWAP_USED" -ge 1000 ]; then
      echo "Status: CRITICAL"
      echo "Reason: Swap usage >= 1000MB indicates severe memory pressure"
    elif [ "$SWAP_USED" -ge 100 ]; then
      echo "Status: WARNING"
      echo "Reason: Swap usage >= 100MB indicates memory pressure"
    else
      echo "Status: OK"
    fi
    ;;
  *)
    echo "Status: SKIP"
    echo "Reason: OS '$OS' not supported"
    ;;
esac
echo ""

# ==============================================================================
# Check 3: Disk I/O Wait
# ==============================================================================
echo "--- DISK CHECK ---"
case "$OS" in
  Linux)
    if command -v iostat &> /dev/null; then
      IO_WAIT=$(iostat -x 1 2 2>/dev/null | tail -n +4 | awk 'NF && !/^$/ {sum+=$4; count++} END {if(count>0) printf "%.1f", sum/count; else print "0"}')
      echo "I/O Wait: ${IO_WAIT}%"
    else
      # Fallback to vmstat
      IO_WAIT=$(vmstat 1 2 2>/dev/null | tail -1 | awk '{print $16}' || echo "0")
      echo "I/O Wait: ${IO_WAIT}% (vmstat wa)"
    fi
    
    # Use awk for floating point comparison (bc may not be available)
    STATUS=$(awk -v iowait="$IO_WAIT" 'BEGIN {
      if (iowait >= 30) print "CRITICAL";
      else if (iowait >= 10) print "WARNING";
      else print "OK";
    }')
    echo "Status: $STATUS"
    
    if [ "$STATUS" = "CRITICAL" ]; then
      echo "Reason: I/O wait >= 30%"
    elif [ "$STATUS" = "WARNING" ]; then
      echo "Reason: I/O wait >= 10%"
    fi
    ;;
  Darwin)
    IO_WAIT=$(iostat -c 2 -w 1 disk0 2>/dev/null | tail -1 | awk '{print $3}' || echo "0")
    echo "I/O Wait: ${IO_WAIT}%"
    
    STATUS=$(awk -v iowait="$IO_WAIT" 'BEGIN {
      if (iowait >= 30) print "CRITICAL";
      else if (iowait >= 10) print "WARNING";
      else print "OK";
    }')
    echo "Status: $STATUS"
    
    if [ "$STATUS" = "CRITICAL" ]; then
      echo "Reason: I/O wait >= 30%"
    elif [ "$STATUS" = "WARNING" ]; then
      echo "Reason: I/O wait >= 10%"
    fi
    ;;
  *)
    echo "Status: SKIP"
    echo "Reason: OS '$OS' not supported"
    ;;
esac
echo ""

# ==============================================================================
# Check 4: Network Packet Drops (2-second delta — avoids false positives from
# cumulative counters on long-running servers)
# ==============================================================================
echo "--- NETWORK CHECK ---"
case "$OS" in
  Linux)
    if command -v ip &> /dev/null; then
      RX1=$(ip -s link 2>/dev/null | grep -A1 "RX:" | awk 'NR%3==2 {sum+=$4} END {print sum+0}')
      TX1=$(ip -s link 2>/dev/null | grep -A1 "TX:" | awk 'NR%3==2 {sum+=$4} END {print sum+0}')
      sleep 2
      RX2=$(ip -s link 2>/dev/null | grep -A1 "RX:" | awk 'NR%3==2 {sum+=$4} END {print sum+0}')
      TX2=$(ip -s link 2>/dev/null | grep -A1 "TX:" | awk 'NR%3==2 {sum+=$4} END {print sum+0}')
      RX_DROPS=$(( (RX2 - RX1) / 2 ))
      TX_DROPS=$(( (TX2 - TX1) / 2 ))
    else
      RX_DROPS=0
      TX_DROPS=0
    fi
    TOTAL_DROPS=$((RX_DROPS + TX_DROPS))
    echo "RX Drops: ${RX_DROPS}/s"
    echo "TX Drops: ${TX_DROPS}/s"
    echo "Total Drops: ${TOTAL_DROPS}/s"

    if [ "$TOTAL_DROPS" -ge 50 ]; then
      echo "Status: CRITICAL"
      echo "Reason: Drop rate >= 50/s (active packet loss)"
    elif [ "$TOTAL_DROPS" -ge 5 ]; then
      echo "Status: WARNING"
      echo "Reason: Drop rate >= 5/s"
    else
      echo "Status: OK"
    fi
    ;;
  Darwin)
    # Link# rows come in two forms:
    #   NF=10  (no MAC): Name Mtu Network <Link#N> Ipkts Ierrs Ibytes Opkts Oerrs Obytes Coll
    #   NF=11 (with MAC): Name Mtu Network <Link#N> MAC   Ipkts Ierrs Ibytes Opkts Oerrs Obytes Coll
    # Skip non-Link# rows (IP address duplicates) to avoid double-counting.
    RX1=$(netstat -i -b 2>/dev/null | awk '/Link#/ { if(NF==10) rx+=$5; else if(NF==11) rx+=$6 } END {print rx+0}')
    TX1=$(netstat -i -b 2>/dev/null | awk '/Link#/ { if(NF==10) tx+=$8; else if(NF==11) tx+=$9 } END {print tx+0}')
    sleep 2
    RX2=$(netstat -i -b 2>/dev/null | awk '/Link#/ { if(NF==10) rx+=$5; else if(NF==11) rx+=$6 } END {print rx+0}')
    TX2=$(netstat -i -b 2>/dev/null | awk '/Link#/ { if(NF==10) tx+=$8; else if(NF==11) tx+=$9 } END {print tx+0}')
    RX_DROPS=$(( (RX2 - RX1) / 2 ))
    TX_DROPS=$(( (TX2 - TX1) / 2 ))
    TOTAL_DROPS=$((RX_DROPS + TX_DROPS))
    echo "RX Drops: ${RX_DROPS}/s"
    echo "TX Drops: ${TX_DROPS}/s"
    echo "Total Drops: ${TOTAL_DROPS}/s"

    if [ "$TOTAL_DROPS" -ge 50 ]; then
      echo "Status: CRITICAL"
      echo "Reason: Drop rate >= 50/s (active packet loss)"
    elif [ "$TOTAL_DROPS" -ge 5 ]; then
      echo "Status: WARNING"
      echo "Reason: Drop rate >= 5/s"
    else
      echo "Status: OK"
    fi
    ;;
  *)
    echo "Status: SKIP"
    echo "Reason: OS '$OS' not supported"
    ;;
esac

echo ""
echo "=== QUICK CHECK COMPLETE ==="
