#!/bin/bash

# Frontend Testing Script
# Verifies frontend is running and accessible

set -e

FRONTEND_URL="http://localhost:5173"
API_URL="http://localhost:8000"
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================="
echo "Frontend Testing Script"
echo -e "=====================================${NC}"
echo ""

# Test 1: Frontend accessibility
echo -e "${YELLOW}Test 1: Check Frontend Accessibility${NC}"
echo "URL: $FRONTEND_URL"
echo ""

if curl -s $FRONTEND_URL | grep -q "Task Queue Dashboard"; then
    echo -e "${GREEN}✓ Frontend is accessible${NC}"
else
    echo -e "${RED}✗ Frontend not responding correctly${NC}"
fi
echo ""

# Test 2: API connectivity
echo -e "${YELLOW}Test 2: Check API Connectivity${NC}"
echo "URL: $API_URL/health"
echo ""

if curl -s $API_URL/health | grep -q '"status"'; then
    echo -e "${GREEN}✓ API is accessible from frontend${NC}"
else
    echo -e "${RED}✗ API not responding${NC}"
fi
echo ""

# Test 3: Frontend dependencies
echo -e "${YELLOW}Test 3: Check Frontend Dependencies${NC}"
echo "Checking for required JS libraries..."
echo ""

frontend_html=$(curl -s $FRONTEND_URL)

if echo $frontend_html | grep -q "react"; then
    echo -e "${GREEN}✓ React loaded${NC}"
else
    echo -e "${RED}✗ React not loaded${NC}"
fi

if echo $frontend_html | grep -q "recharts\|chart"; then
    echo -e "${GREEN}✓ Charts library loaded${NC}"
else
    echo -e "${YELLOW}✓ Charts library status unknown${NC}"
fi
echo ""

echo -e "${BLUE}=====================================${NC}"
echo "Frontend test complete!"
echo -e "${BLUE}=====================================${NC}"
echo ""
echo "To access the frontend:"
echo -e "  ${YELLOW}http://localhost:5173${NC}"
echo ""
