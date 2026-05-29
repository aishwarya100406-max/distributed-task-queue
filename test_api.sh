#!/bin/bash

# API Testing Script
# Tests all major API endpoints

set -e

API_URL="http://localhost:8000"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================="
echo "API Testing Script"
echo -e "=====================================${NC}"
echo ""

# Test 1: Health Check
echo -e "${YELLOW}Test 1: Health Check${NC}"
echo "Command: curl $API_URL/health"
echo ""
response=$(curl -s $API_URL/health)
if echo $response | grep -q '"status"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    echo "Response: $response"
else
    echo -e "${RED}✗ FAILED${NC}"
    echo "Response: $response"
fi
echo ""

# Test 2: List Workers
echo -e "${YELLOW}Test 2: List Workers${NC}"
echo "Command: curl $API_URL/api/workers"
echo ""
response=$(curl -s $API_URL/api/workers)
if echo $response | grep -q '"total"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    worker_count=$(echo $response | grep -o '"total":[0-9]*' | cut -d: -f2)
    echo "Workers found: $worker_count"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

# Test 3: Get Queue Stats
echo -e "${YELLOW}Test 3: Get Queue Statistics${NC}"
echo "Command: curl $API_URL/api/queues"
echo ""
response=$(curl -s $API_URL/api/queues)
if echo $response | grep -q '"queues"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

# Test 4: Get Stats
echo -e "${YELLOW}Test 4: Get Statistics${NC}"
echo "Command: curl $API_URL/api/stats"
echo ""
response=$(curl -s $API_URL/api/stats)
if echo $response | grep -q '"total_tasks"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    echo "Response: $response"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

# Test 5: Submit Task
echo -e "${YELLOW}Test 5: Submit Task${NC}"
echo "Command: Submit image_resize task"
echo ""
response=$(curl -s -X POST $API_URL/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.image_resize",
    "args": ["https://via.placeholder.com/600x400.png", 800, 600],
    "kwargs": {},
    "priority": "normal"
  }')

if echo $response | grep -q '"task_id"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    task_id=$(echo $response | grep -o '"task_id":"[^"]*' | cut -d'"' -f4)
    echo "Task ID: $task_id"
    echo ""
    
    # Test 6: Check Task Status
    echo -e "${YELLOW}Test 6: Check Task Status${NC}"
    echo "Command: curl $API_URL/api/tasks/$task_id"
    echo ""
    sleep 3
    response=$(curl -s $API_URL/api/tasks/$task_id)
    if echo $response | grep -q '"status"'; then
        echo -e "${GREEN}✓ PASSED${NC}"
        status=$(echo $response | grep -o '"status":"[^"]*' | cut -d'"' -f4)
        echo "Task Status: $status"
    else
        echo -e "${RED}✗ FAILED${NC}"
    fi
else
    echo -e "${RED}✗ FAILED${NC}"
    echo "Response: $response"
fi
echo ""

# Test 7: List Tasks
echo -e "${YELLOW}Test 7: List Tasks${NC}"
echo "Command: curl $API_URL/api/tasks?limit=10"
echo ""
response=$(curl -s "$API_URL/api/tasks?limit=10")
if echo $response | grep -q '"tasks"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    task_count=$(echo $response | grep -o '"total":[0-9]*' | cut -d: -f2)
    echo "Tasks in database: $task_count"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

# Test 8: Metrics
echo -e "${YELLOW}Test 8: Prometheus Metrics${NC}"
echo "Command: curl $API_URL/metrics"
echo ""
response=$(curl -s $API_URL/metrics)
if echo $response | grep -q 'task_queue_depth'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    echo "Metrics endpoint working correctly"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

# Test 9: Get DLQ
echo -e "${YELLOW}Test 9: Get Dead Letter Queue${NC}"
echo "Command: curl $API_URL/api/dlq"
echo ""
response=$(curl -s $API_URL/api/dlq)
if echo $response | grep -q '"total"'; then
    echo -e "${GREEN}✓ PASSED${NC}"
    dlq_count=$(echo $response | grep -o '"total":[0-9]*' | cut -d: -f2)
    echo "DLQ entries: $dlq_count"
else
    echo -e "${RED}✗ FAILED${NC}"
fi
echo ""

echo -e "${BLUE}====================================="
echo "Testing Complete!"
echo -e "=====================================${NC}"
