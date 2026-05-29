#!/bin/bash

# Master Test Script
# Runs all test suites

set -e

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}"
echo "============================================================="
echo "   Distributed Task Queue - Complete Test Suite"
echo "============================================================="
echo -e "${NC}"
echo ""

# Check if all scripts exist
required_scripts=("test_api.sh" "test_workers.sh" "test_load.sh" "test_frontend.sh")
for script in "${required_scripts[@]}"; do
    if [ ! -f "$script" ]; then
        echo -e "${YELLOW}Warning: $script not found${NC}"
    fi
done

echo -e "${YELLOW}Starting complete test suite...${NC}"
echo ""

# Make scripts executable
chmod +x test_*.sh 2>/dev/null || true

# Test 1: API
echo -e "${BLUE}[1/4] Running API Tests${NC}"
echo "================================================"
bash test_api.sh
echo ""

# Test 2: Workers
echo -e "${BLUE}[2/4] Running Worker Tests${NC}"
echo "================================================"
bash test_workers.sh
echo ""

# Test 3: Frontend
echo -e "${BLUE}[3/4] Running Frontend Tests${NC}"
echo "================================================"
bash test_frontend.sh
echo ""

# Test 4: Load
echo -e "${BLUE}[4/4] Running Load Tests${NC}"
echo "================================================"
bash test_load.sh
echo ""

echo -e "${GREEN}"
echo "============================================================="
echo "   All Tests Complete!"
echo "============================================================="
echo -e "${NC}"
echo ""
echo "Next Steps:"
echo "  1. Review results above"
echo "  2. Check frontend at http://localhost:5173"
echo "  3. Monitor workers at http://localhost:5555 (Flower)"
echo "  4. Check metrics at http://localhost:8000/metrics"
echo ""
