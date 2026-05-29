#!/bin/bash

# Worker Testing Script
# Tests worker status, health, and task processing

set -e

API_URL="http://localhost:8000"
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================="
echo "Worker Testing Script"
echo -e "=====================================${NC}"
echo ""

# Test 1: List Workers
echo -e "${YELLOW}Test 1: List All Workers${NC}"
echo "Command: curl $API_URL/api/workers"
echo ""

response=$(curl -s $API_URL/api/workers)

if echo $response | grep -q '"total"'; then
    total=$(echo $response | grep -o '"total":[0-9]*' | cut -d: -f2)
    echo -e "${GREEN}✓ Found $total workers${NC}"
    echo ""
    echo "Worker Details:"
    echo $response | python3 -c "import sys, json; data=json.load(sys.stdin); [print(f\"  - {w['id']}: {w['status']} ({w['pool']} concurrency)\") for w in data['workers']]"
else
    echo -e "${RED}✗ Failed to list workers${NC}"
fi
echo ""

# Test 2: Worker Status
echo -e "${YELLOW}Test 2: Individual Worker Status${NC}"
echo ""

worker_id=$(curl -s $API_URL/api/workers | python3 -c "import sys, json; data=json.load(sys.stdin); print(data['workers'][0]['id'] if data['workers'] else 'none')")

if [ "$worker_id" != "none" ]; then
    echo "Testing worker: $worker_id"
    echo ""
    
    response=$(curl -s $API_URL/api/workers/$worker_id)
    
    if echo $response | grep -q '"status"'; then
        echo -e "${GREEN}✓ Worker status retrieved${NC}"
        echo $response | python3 -m json.tool | head -20
    else
        echo -e "${RED}✗ Failed to get worker status${NC}"
    fi
else
    echo -e "${RED}✗ No workers available to test${NC}"
fi
echo ""

# Test 3: Submit Task and Monitor
echo -e "${YELLOW}Test 3: Submit Task and Monitor Processing${NC}"
echo ""

echo "Submitting a task..."
response=$(curl -s -X POST $API_URL/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.ml_inference",
    "args": ["linear_regression", [1.0, 2.0, 3.0]],
    "priority": "normal"
  }')

task_id=$(echo $response | grep -o '"task_id":"[^"]*' | cut -d'"' -f4)

if [ -n "$task_id" ]; then
    echo -e "${GREEN}✓ Task submitted: $task_id${NC}"
    echo ""
    
    echo "Monitoring task execution..."
    for i in {1..15}; do
        response=$(curl -s $API_URL/api/tasks/$task_id)
        status=$(echo $response | grep -o '"status":"[^"]*' | cut -d'"' -f4)
        
        printf "[%02d] Task Status: %-10s" $i $status
        
        if [ "$status" == "success" ] || [ "$status" == "failure" ]; then
            echo ""
            echo -e "${GREEN}✓ Task execution complete${NC}"
            break
        fi
        
        echo " (waiting...)"
        sleep 1
    done
else
    echo -e "${RED}✗ Failed to submit task${NC}"
fi
echo ""

echo -e "${BLUE}=====================================${NC}"
echo "Worker test complete!"
echo -e "${BLUE}=====================================${NC}"
