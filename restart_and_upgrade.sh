#!/bin/bash

# Hikvision Attendance Module - Proper Restart & Upgrade Script
# Use this when adding new fields or making structural changes

echo "========================================"
echo "Hikvision Attendance Module Upgrade"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Kill existing Odoo processes
echo -e "${YELLOW}Step 1: Killing existing Odoo processes...${NC}"
pkill -9 -f odoo-bin

# Wait for processes to terminate
sleep 3

# Check if any Odoo process still running
if pgrep -f odoo-bin > /dev/null; then
    echo -e "${RED}Warning: Some Odoo processes still running${NC}"
    echo "Attempting forced kill..."
    killall -9 python3
    sleep 2
else
    echo -e "${GREEN}✓ All Odoo processes terminated${NC}"
fi

echo ""

# Step 2: Start Odoo with upgrade flag
echo -e "${YELLOW}Step 2: Starting Odoo with upgrade flag...${NC}"
echo "This will take 30-60 seconds..."
echo ""

cd /home/miki/Downloads/odoo19Enterprise/server

# Start Odoo with upgrade
./odoo-bin -c debian/odoo.conf -d odoopwd -u hikvision_attendance

# Note: This script will keep running as Odoo runs in foreground
# Press Ctrl+C to stop Odoo when you're done testing

echo ""
echo -e "${GREEN}========================================"
echo "Odoo should now be starting..."
echo "========================================${NC}"
echo ""
echo "Wait for message: 'Modules loaded' and 'HTTP service running'"
echo "Then open browser to: http://localhost:8088"
echo ""
echo "To test:"
echo "1. Go to Employees menu"
echo "2. Open any employee"
echo "3. Check for 'Overtime' tab"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop Odoo when done${NC}"
