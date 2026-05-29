#!/bin/bash

# Load Testing Script
# Floods the queue with tasks and monitors performance

set -e

API_URL="http://localhost:8000"
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================="
echo "Load Testing Script"
echo -e "=====================================${NC}"
echo ""

echo -e "${YELLOW}Submitting 100 tasks across all priorities...${NC}"
echo ""

task_ids=()

# Submit high priority tasks
echo "Submitting 30 HIGH priority tasks..."
for i in {1..30}; do
    response=$(curl -s -X POST $API_URL/api/tasks/submit \
      -H "Content-Type: application/json" \
      -d "{
        \"task_name\": \"tasks.demo_tasks.generate_report\",
        \"args\": [\"sales\", \"csv\"],
        \"priority\": \"high\"
      }")
    
    task_id=$(echo $response | grep -o '"task_id":"[^"]*' | cut -d'"' -f4)
    task_ids+=("$task_id")
    echo -n "."
done
echo ""
echo -e "${GREEN}✓ 30 HIGH priority tasks submitted${NC}"

# Submit normal priority tasks
echo "Submitting 35 NORMAL priority tasks..."
for i in {1..35}; do
    response=$(curl -s -X POST $API_URL/api/tasks/submit \
      -H "Content-Type: application/json" \
      -d "{
        \"task_name\": \"tasks.demo_tasks.ml_inference\",
        \"args\": [\"linear_regression\", [1.0, 2.0, 3.0]],
        \"priority\": \"normal\"
      }")
    
    task_id=$(echo $response | grep -o '"task_id":"[^"]*' | cut -d'"' -f4)
    task_ids+=("$task_id")
    echo -n "."
done
echo ""
echo -e "${GREEN}✓ 35 NORMAL priority tasks submitted${NC}"

# Submit low priority tasks
echo "Submitting 35 LOW priority tasks..."
for i in {1..35}; do
    response=$(curl -s -X POST $API_URL/api/tasks/submit \
      -H "Content-Type: application/json" \
      -d "{
        \"task_name\": \"tasks.demo_tasks.data_export\",
        \"args\": [\"users\", {}],
        \"priority\": \"low\"
      }")
    
    task_id=$(echo $response | grep -o '"task_id":"[^"]*' | cut -d'"' -f4)
    task_ids+=("$task_id")
    echo -n "."
done
echo ""
echo -e "${GREEN}✓ 35 LOW priority tasks submitted${NC}"

echo ""
echo -e "${BLUE}=====================================${NC}"
echo "Total tasks submitted: ${#task_ids[@]}"
echo -e "${BLUE}=====================================${NC}"
echo ""

# Monitor execution
echo -e "${YELLOW}Monitoring task execution...${NC}"
echo ""

for i in {1..60}; do
    # Get stats
    response=$(curl -s $API_URL/api/stats)
    total=$(echo $response | grep -o '"total_tasks":[0-9]*' | cut -d: -f2)
    success=$(echo $response | grep -o '"success_tasks":[0-9]*' | cut -d: -f2)
    failed=$(echo $response | grep -o '"failed_tasks":[0-9]*' | cut -d: -f2)
    pending=$(echo $response | grep -o '"pending_tasks":[0-9]*' | cut -d: -f2)
    
    # Get queues
    response=$(curl -s $API_URL/api/queues)
    high_queue=$(echo $response | grep -o '"high_priority":{[^}]*"total":[0-9]*' | grep -o '"total":[0-9]*' | cut -d: -f2)
    default_queue=$(echo $response | grep -o '"default":{[^}]*"total":[0-9]*' | cut -d: -f2 | head -1)
    low_queue=$(echo $response | grep -o '"low_priority":{[^}]*"total":[0-9]*' | grep -o '"total":[0-9]*' | cut -d: -f2)
    
    printf "[%02d] Total: %3d | Success: %3d | Failed: %3d | Pending: %3d | Queues: H:%2d D:%2d L:%2d\r" \
        $i $total $success $failed $pending $high_queue $default_queue $low_queue
    
    if [ "$pending" == "0" ] && [ "$high_queue" == "0" ] && [ "$default_queue" == "0" ] && [ "$low_queue" == "0" ]; then
        break
    fi
    
    sleep 2
done

echo ""
echo ""
echo -e "${GREEN}=====================================${NC}"
echo "Load test complete!"
echo -e "${GREEN}=====================================${NC}"
echo ""

# Final stats
echo "Final Statistics:"
response=$(curl -s $API_URL/api/stats)
echo $response | python3 -m json.tool
