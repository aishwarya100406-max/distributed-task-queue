# Complete Testing Guide for Distributed Task Queue

## Prerequisites

- Docker & Docker Compose installed
- Git installed
- curl or Postman (for API testing)
- Browser (for UI testing)

## Phase 1: Local Setup & Verification (5-10 minutes)

### Step 1: Clone and Setup

```bash
# Clone the repository
git clone https://github.com/aishwarya100406-max/distributed-task-queue.git
cd distributed-task-queue

# Copy environment file
cp .env.example .env

# Verify folder structure
tree -L 2
```

### Step 2: Start All Services

```bash
# Start all containers
docker-compose up -d

# Check status
docker-compose ps

# Expected output:
# CONTAINER ID   IMAGE                COMMAND                  STATUS
# ...            task-queue-redis     redis-server             Up
# ...            task-queue-postgres  postgres                 Up
# ...            task-queue-api       uvicorn main:app         Up
# ...            task-queue-worker-*  celery -A celery_app     Up (3 workers)
# ...            task-queue-flower    flower                   Up
# ...            task-queue-frontend  npm run dev              Up
```

### Step 3: Initialize Database

```bash
# Run database initialization
docker-compose exec api python -c "from database.connection import init_db; init_db()"

# Expected output:
# INFO:root:Database tables initialized successfully
```

### Step 4: Verify All Services Are Healthy

```bash
# Check API health
curl http://localhost:8000/health

# Expected output:
# {
#   "status": "healthy",
#   "checks": {
#     "redis": "connected",
#     "postgres": "connected",
#     "workers": "3 active"
#   }
# }
```

---

## Phase 2: API Testing (10-15 minutes)

### Test 2.1: View API Documentation

```bash
# Open in browser
http://localhost:8000/docs

# You should see interactive Swagger UI with all endpoints
```

### Test 2.2: Test Task Submission

```bash
# Submit an image resize task
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.image_resize",
    "args": ["https://via.placeholder.com/600x400.png", 800, 600],
    "kwargs": {},
    "priority": "normal"
  }'

# Expected output:
# {
#   "task_id": "abc123def456",
#   "status": "submitted",
#   "queue": "default",
#   "priority": "normal"
# }
```

### Test 2.3: Check Task Status

```bash
# Replace TASK_ID with the task_id from above
TASK_ID="abc123def456"

curl http://localhost:8000/api/tasks/$TASK_ID

# Expected output (after ~5 seconds):
# {
#   "id": "abc123def456",
#   "task_name": "tasks.demo_tasks.image_resize",
#   "status": "success",
#   "result": {...},
#   ...
# }
```

### Test 2.4: List All Tasks

```bash
curl 'http://localhost:8000/api/tasks?limit=10&offset=0'

# Expected output:
# {
#   "total": 1,
#   "limit": 10,
#   "offset": 0,
#   "tasks": [
#     {"id": "abc123def456", "task_name": "...", ...}
#   ]
# }
```

### Test 2.5: Test All Task Types

#### Send Email Task
```bash
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.send_email_notification",
    "args": ["test@example.com", "Test Subject", "Test body"],
    "priority": "high"
  }'
```

#### Generate Report Task
```bash
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.generate_report",
    "args": ["sales", "csv"],
    "priority": "normal"
  }'
```

#### ML Inference Task
```bash
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.ml_inference",
    "args": ["linear_regression", [1.0, 2.0, 3.0]],
    "priority": "normal"
  }'
```

#### Data Export Task
```bash
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.data_export",
    "args": ["users", {"status": "active"}],
    "priority": "low"
  }'
```

### Test 2.6: Test Queue Management

```bash
# Get queue statistics
curl http://localhost:8000/api/queues

# Expected output:
# {
#   "queues": {
#     "high_priority": {"name": "high_priority", "active": 0, "reserved": 0, "total": 0},
#     "default": {"name": "default", "active": 0, "reserved": 0, "total": 0},
#     "low_priority": {"name": "low_priority", "active": 0, "reserved": 0, "total": 0}
#   }
# }
```

### Test 2.7: Test Worker Management

```bash
# List all workers
curl http://localhost:8000/api/workers

# Expected output:
# {
#   "total": 3,
#   "workers": [
#     {
#       "id": "worker-high@...",
#       "hostname": "worker-high@...",
#       "status": "online",
#       "pool": 4,
#       "active_tasks_count": 0
#     },
#     ...
#   ]
# }
```

### Test 2.8: Test Metrics Endpoint

```bash
# Get Prometheus metrics
curl http://localhost:8000/metrics

# Should see metrics like:
# task_queue_depth{queue="default"} 0
# tasks_total{queue="default",status="success"} 1
# active_workers 3

# Get custom stats
curl http://localhost:8000/api/stats

# Expected output:
# {
#   "total_tasks": 5,
#   "success_tasks": 5,
#   "failed_tasks": 0,
#   "pending_tasks": 0,
#   "success_rate": 100.0,
#   "avg_latency_seconds": 0.45
# }
```

---

## Phase 3: Frontend Testing (5-10 minutes)

### Test 3.1: Access Dashboard

```bash
# Open in browser
http://localhost:5173

# You should see:
# - Task Queue System header
# - Navigation: Dashboard, Tasks, Workers, DLQ
# - Dashboard page with metrics and charts
```

### Test 3.2: Test Dashboard Metrics

1. **Metrics Cards** - Should display:
   - Throughput (tasks/min)
   - Success Rate (%)
   - P95 Latency (ms)
   - Active Workers (count)

2. **Queue Depth Chart** - Real-time line chart updating every 2 seconds

3. **Throughput Chart** - Bar chart showing tasks over time

4. **Worker Grid** - Cards showing each worker's status

### Test 3.3: Test Task Submission Form

1. Click "Submit New Task" form on Dashboard
2. Select "Image Resize" from task dropdown
3. Change width to 1024
4. Select "high" priority
5. Click "Submit Task"
6. Should see success message
7. Task should appear in queue depth chart

### Test 3.4: Test Tasks Page

1. Navigate to "Tasks" tab
2. Should see table with:
   - Task Name
   - Status (pending/started/success/failure)
   - Queue
   - Created time
   - Action buttons

3. Click "View" on any task
4. Should see modal with full task details:
   - Task ID
   - Arguments
   - Result (if completed)
   - Error (if failed)
   - Traceback (if failed)

5. Test filters:
   - Filter by Status: "success"
   - Filter by Queue: "high_priority"
   - Verify table updates

### Test 3.5: Test Workers Page

1. Navigate to "Workers" tab
2. Should see grid of worker cards
3. Each card shows:
   - Worker hostname
   - Status (online/offline)
   - Concurrency (4)
   - Active tasks count

### Test 3.6: Test DLQ (Dead Letter Queue) Page

1. Navigate to "DLQ" tab
2. Initially should show "No dead letter queue entries"
3. (We'll populate this in Phase 4)

---

## Phase 4: Load Testing & Auto-Scaling (10-15 minutes)

### Test 4.1: Flood Queue with Tasks

```bash
# Submit 500 tasks rapidly to test auto-scaling
docker-compose exec api python demo/flood_queue.py

# Expected output:
# INFO:__main__:Starting queue flood test...
# INFO:__main__:Successfully submitted 500 tasks!
# INFO:__main__:Monitor at http://localhost:5173
# INFO:__main__:Flower at http://localhost:5555
```

### Test 4.2: Monitor Queue Depth in Real-Time

1. Open Frontend at http://localhost:5173
2. Watch "Queue Depth" chart on Dashboard
3. Should see rapid increase as tasks fill queues
4. As workers process, should see gradual decrease
5. Check "Throughput" metric updates

### Test 4.3: Monitor in Flower

```bash
# Open Flower (Celery monitoring tool)
http://localhost:5555

# You should see:
# - Active tasks being processed
# - Worker statuses
# - Task history
# - Real-time task execution
```

### Test 4.4: Monitor Worker CPU/Memory

```bash
# Check container resource usage
docker stats --no-stream

# Expected output:
# CONTAINER ID   CPU %     MEM USAGE / LIMIT
# ...            45.2%     150MiB / 512MiB       (workers working hard)
# ...            2.1%      50MiB / 256MiB        (API idle)
```

### Test 4.5: Verify Queue Metrics

```bash
# Check queue depths
curl http://localhost:8000/api/queues

# Should show non-zero queue depths during flood
```

---

## Phase 5: Failure Handling & DLQ Testing (10 minutes)

### Test 5.1: Simulate Task Failures

```bash
# Submit tasks that will fail
docker-compose exec api python demo/simulate_failures.py

# Expected output:
# INFO:__main__:Starting failure simulation...
# INFO:__main__:Successfully submitted 20 tasks that will fail!
```

### Test 5.2: Monitor Task Failures

1. Go to Frontend Tasks page
2. Filter by Status: "failure"
3. Should see failed tasks appear
4. Click "View" to see error and traceback

### Test 5.3: Check Dead Letter Queue

```bash
# Get DLQ entries
curl http://localhost:8000/api/dlq

# Expected output:
# {
#   "total": 20,
#   "entries": [
#     {
#       "id": "dlq-123",
#       "task_id": "abc-456",
#       "task_name": "tasks.demo_tasks.image_resize",
#       "error": "...",
#       "retry_count": 0,
#       "failed_at": "2024-01-15T10:30:00"
#     },
#     ...
#   ]
# }
```

### Test 5.4: Test DLQ Retry

```bash
# Get a DLQ entry ID
DLQ_ID="dlq-123"

# Retry it
curl -X POST http://localhost:8000/api/dlq/$DLQ_ID/retry

# Expected output:
# {
#   "status": "retried",
#   "new_task_id": "new-task-789"
# }

# Check if new task was created
curl http://localhost:8000/api/tasks/new-task-789
```

### Test 5.5: Test DLQ Dismiss

```bash
# Dismiss a DLQ entry
DLQ_ID="dlq-456"
curl -X DELETE http://localhost:8000/api/dlq/$DLQ_ID

# Expected output:
# {"status": "dismissed"}

# Verify it's gone
curl http://localhost:8000/api/dlq
```

### Test 5.6: Test Frontend DLQ Page

1. Navigate to DLQ tab
2. Should see failed tasks with error details
3. Click "Retry" button - should requeue task
4. Click "Dismiss" button - should delete from DLQ
5. See count decrease

---

## Phase 6: Priority Queue Testing (5 minutes)

### Test 6.1: Submit Tasks with Different Priorities

```bash
# High priority task
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.generate_report",
    "args": ["sales", "csv"],
    "priority": "high"
  }'

# Normal priority task
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.generate_report",
    "args": ["users", "json"],
    "priority": "normal"
  }'

# Low priority task
curl -X POST http://localhost:8000/api/tasks/submit \
  -H "Content-Type: application/json" \
  -d '{
    "task_name": "tasks.demo_tasks.generate_report",
    "args": ["reports", "csv"],
    "priority": "low"
  }'
```

### Test 6.2: Verify Tasks in Correct Queues

```bash
# Check queues
curl http://localhost:8000/api/queues

# Verify:
# - High priority task in "high_priority" queue
# - Normal in "default" queue
# - Low in "low_priority" queue
```

### Test 6.3: Monitor Processing Order

1. Open Frontend Tasks page
2. Submit all 3 priorities at same time
3. High priority should complete first
4. Verify in Flower (http://localhost:5555)

---

## Phase 7: Logs & Debugging (5 minutes)

### Test 7.1: Check API Logs

```bash
docker-compose logs -f api

# Should see:
# - Task submissions
# - Health checks
# - API requests
```

### Test 7.2: Check Worker Logs

```bash
docker-compose logs -f worker-high
docker-compose logs -f worker-default
docker-compose logs -f worker-low

# Should see:
# - Task execution
# - Task completion
# - Retries
```

### Test 7.3: Check Redis

```bash
# Connect to Redis
docker-compose exec redis redis-cli

# Check keys
> KEYS *

# Monitor activity
> MONITOR

# Check queue depth
> LLEN celery
```

### Test 7.4: Check PostgreSQL

```bash
# Connect to database
docker-compose exec postgres psql -U user -d task_queue

# Check tables
> \dt

# Count tasks
> SELECT COUNT(*) FROM tasks;
> SELECT status, COUNT(*) FROM tasks GROUP BY status;

# Check DLQ
> SELECT * FROM dlq_entries LIMIT 5;
```

---

## Phase 8: Cleanup & Next Steps

### Test 8.1: Clean Up Containers

```bash
# Stop all containers
docker-compose down

# Remove volumes (WARNING: deletes data)
docker-compose down -v
```

### Test 8.2: View Test Summary

```bash
# All phases completed successfully if:
# ✓ All 3 workers are online
# ✓ API responds to health checks
# ✓ Tasks submit successfully
# ✓ Tasks complete with correct status
# ✓ Frontend displays real-time data
# ✓ Failed tasks go to DLQ
# ✓ DLQ retry works
# ✓ Priority queues are respected
# ✓ Metrics are collected
# ✓ Logs are clear
```

---

## Troubleshooting

### Issue: Containers fail to start

```bash
# Check logs
docker-compose logs

# Ensure ports are free
lsof -i :8000  # API port
lsof -i :5173  # Frontend port
lsof -i :5555  # Flower port
lsof -i :6379  # Redis port
lsof -i :5432  # PostgreSQL port

# Rebuild images
docker-compose build --no-cache
docker-compose up -d
```

### Issue: Tasks not being processed

```bash
# Check worker status
curl http://localhost:8000/api/workers

# Check worker logs
docker-compose logs worker-high

# Verify Celery connection
docker-compose exec api python -c "from celery_app import app; app.connection().connect()"
```

### Issue: Database errors

```bash
# Reinitialize database
docker-compose down -v
docker-compose up -d
docker-compose exec api python -c "from database.connection import init_db; init_db()"
```

### Issue: Frontend not showing data

```bash
# Check API connectivity
curl http://localhost:8000/api/stats

# Check browser console for errors
# (F12 -> Console tab)

# Check CORS issues
curl -H "Origin: http://localhost:5173" http://localhost:8000/health -v
```

---

## Performance Benchmarks

After completing all tests, you should see:

| Metric | Expected Value |
|--------|----------------|
| Task Throughput | 100-150 tasks/min |
| Success Rate | 95%+ (with flood test) |
| P50 Latency | 50-100ms |
| P95 Latency | 200-500ms |
| Active Workers | 3 (locally) |
| Queue Depth | 0-50 (depends on load) |

---

## Next Steps

1. **Kubernetes Deployment** - Deploy to K8s cluster
2. **Performance Tuning** - Adjust worker concurrency, pool size
3. **Monitoring** - Set up Prometheus + Grafana
4. **CI/CD** - Add GitHub Actions workflow
5. **Production** - Deploy with proper SSL, auth, backup strategy

---

## Test Checklist

- [ ] Phase 1: Local setup complete
- [ ] Phase 2: All API endpoints working
- [ ] Phase 3: Frontend displaying correctly
- [ ] Phase 4: Load test successful
- [ ] Phase 5: DLQ working correctly
- [ ] Phase 6: Priority queues functional
- [ ] Phase 7: Logs clear and informative
- [ ] Phase 8: Cleanup successful

**Total Testing Time: ~45-60 minutes**
