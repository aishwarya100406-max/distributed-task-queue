#!/bin/bash

# Quick Start Script for Distributed Task Queue
# Run this script to quickly set up and test the system

set -e

echo "================================"
echo "Distributed Task Queue - Quick Start"
echo "================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Step 1: Check Prerequisites
log_info "Checking prerequisites..."

if ! command -v docker &> /dev/null; then
    log_error "Docker not found. Please install Docker."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    log_error "Docker Compose not found. Please install Docker Compose."
    exit 1
fi

log_info "Docker and Docker Compose found ✓"

# Step 2: Setup Environment
log_info "Setting up environment..."

if [ ! -f ".env" ]; then
    log_info "Creating .env file from template..."
    cp .env.example .env
    log_info ".env file created ✓"
else
    log_warn ".env file already exists, skipping..."
fi

# Step 3: Start Services
log_info "Starting all services..."
log_info "This may take 1-2 minutes on first run..."

docker-compose up -d

# Step 4: Wait for services
log_info "Waiting for services to be ready..."
sleep 30

# Step 5: Check if services are running
log_info "Verifying services..."

if ! docker-compose ps | grep -q "Up"; then
    log_error "Services failed to start."
    log_error "Checking logs..."
    docker-compose logs
    exit 1
fi

log_info "All services running ✓"

# Step 6: Initialize Database
log_info "Initializing database..."

if docker-compose exec -T api python -c "from database.connection import init_db; init_db()" 2>/dev/null; then
    log_info "Database initialized ✓"
else
    log_warn "Database initialization had issues, retrying..."
    sleep 5
    docker-compose exec -T api python -c "from database.connection import init_db; init_db()"
    log_info "Database initialized ✓"
fi

# Step 7: Health Check
log_info "Performing health check..."

for i in {1..10}; do
    if curl -s http://localhost:8000/health > /dev/null; then
        log_info "API health check passed ✓"
        break
    fi
    if [ $i -eq 10 ]; then
        log_error "API health check failed after 10 attempts."
        exit 1
    fi
    sleep 2
done

# Step 8: Display Access Information
echo ""
echo "${GREEN}================================${NC}"
echo "${GREEN}System is Ready!${NC}"
echo "${GREEN}================================${NC}"
echo ""
echo "Access URLs:"
echo "  ${YELLOW}Frontend Dashboard${NC}   → http://localhost:5173"
echo "  ${YELLOW}API Documentation${NC}   → http://localhost:8000/docs"
echo "  ${YELLOW}Health Check${NC}        → http://localhost:8000/health"
echo "  ${YELLOW}Flower Monitoring${NC}   → http://localhost:5555"
echo "  ${YELLOW}Prometheus Metrics${NC}  → http://localhost:8000/metrics"
echo ""
echo "Useful Commands:"
echo "  View logs:         ${YELLOW}docker-compose logs -f api${NC}"
echo "  Stop services:     ${YELLOW}docker-compose down${NC}"
echo "  View database:     ${YELLOW}docker-compose exec postgres psql -U user -d task_queue${NC}"
echo "  Connect to Redis:  ${YELLOW}docker-compose exec redis redis-cli${NC}"
echo ""
echo "Next Steps:"
echo "  1. Open http://localhost:5173 in your browser"
echo "  2. Submit a task from the Dashboard"
echo "  3. Monitor task execution in real-time"
echo "  4. Check Flower at http://localhost:5555"
echo ""
echo "${YELLOW}For detailed testing guide, see TESTING_GUIDE.md${NC}"
echo ""
