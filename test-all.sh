#!/bin/bash

# Test script for Docker signal handling demos
# This script tests all solutions and displays timing results

set -e

echo "=========================================="
echo "Docker Signal Handling Demo Test Script"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to clean up containers
cleanup() {
    docker rm -f demo > /dev/null 2>&1 || true
}

# Ensure cleanup on exit
trap cleanup EXIT

echo -e "${YELLOW}=== Testing Problem Demo ===${NC}"
echo "Building image..."
cd problem-demo
docker build -q -t signal-demo-problem . > /dev/null
docker run -d --name demo -p 6379:6379 signal-demo-problem > /dev/null
sleep 1

# Verify it's running
if redis-cli ping > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Redis is running${NC}"
else
    echo -e "${RED}✗ Redis failed to start${NC}"
    exit 1
fi

# Check PID 1
echo "Checking PID 1 (should be bash)..."
docker exec demo ls -l /proc/1/exe

echo "Stopping container (should take ~10 seconds)..."
START=$(date +%s)
docker stop demo > /dev/null 2>&1
END=$(date +%s)
ELAPSED=$((END - START))
echo -e "${RED}Time taken: ${ELAPSED} seconds${NC}"

if [ $ELAPSED -ge 9 ]; then
    echo -e "${GREEN}✓ Correctly demonstrates the problem (10 second timeout)${NC}"
else
    echo -e "${YELLOW}⚠ Warning: Stopped faster than expected${NC}"
fi

cleanup
cd ..
echo ""

echo -e "${YELLOW}=== Testing Solution 1: exec ===${NC}"
echo "Building image..."
cd solution1-exec
docker build -q -t signal-demo-exec . > /dev/null
docker run -d --name demo -p 6379:6379 signal-demo-exec > /dev/null
sleep 1

# Verify it's running
if redis-cli ping > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Redis is running${NC}"
else
    echo -e "${RED}✗ Redis failed to start${NC}"
    exit 1
fi

# Check PID 1
echo "Checking PID 1 (should be redis-server)..."
docker exec demo ls -l /proc/1/exe

echo "Stopping container (should be instant)..."
START=$(date +%s)
docker stop demo > /dev/null 2>&1
END=$(date +%s)
ELAPSED=$((END - START))
echo -e "${GREEN}Time taken: ${ELAPSED} seconds${NC}"

if [ $ELAPSED -le 2 ]; then
    echo -e "${GREEN}✓ Success! Fast shutdown with exec${NC}"
else
    echo -e "${RED}✗ Failed: Still taking too long${NC}"
fi

cleanup
cd ..
echo ""

echo -e "${YELLOW}=== Testing Solution 2: trap ===${NC}"
echo "Building image..."
cd solution2-trap
docker build -q -t signal-demo-trap . > /dev/null
docker run -d --name demo -p 6379:6379 signal-demo-trap > /dev/null
sleep 1

# Verify it's running
if redis-cli ping > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Redis is running${NC}"
else
    echo -e "${RED}✗ Redis failed to start${NC}"
    exit 1
fi

echo "Stopping container (should show cleanup messages)..."
START=$(date +%s)
docker stop demo > /dev/null 2>&1
END=$(date +%s)
ELAPSED=$((END - START))
echo -e "${GREEN}Time taken: ${ELAPSED} seconds${NC}"

echo "Checking for cleanup messages in logs..."
if docker logs demo 2>&1 | grep -q "Shutting down gracefully"; then
    echo -e "${GREEN}✓ Cleanup messages found:${NC}"
    docker logs demo 2>&1 | tail -n 3
else
    echo -e "${RED}✗ Cleanup messages not found${NC}"
fi

if [ $ELAPSED -le 2 ]; then
    echo -e "${GREEN}✓ Success! Fast shutdown with trap${NC}"
else
    echo -e "${RED}✗ Failed: Still taking too long${NC}"
fi

cleanup
cd ..
echo ""

echo -e "${YELLOW}=== Testing Solution 3: tini ===${NC}"
echo "Building image..."
cd solution3-tini
docker build -q -t signal-demo-tini . > /dev/null
docker run -d --name demo -p 6379:6379 signal-demo-tini > /dev/null
sleep 1

# Verify it's running
if redis-cli ping > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Redis is running${NC}"
else
    echo -e "${RED}✗ Redis failed to start${NC}"
    exit 1
fi

# Check PID 1
echo "Checking PID 1 (should be tini)..."
docker exec demo sh -c "cat /proc/1/cmdline | tr '\0' ' ' && echo"

echo "Stopping container (should be instant)..."
START=$(date +%s)
docker stop demo > /dev/null 2>&1
END=$(date +%s)
ELAPSED=$((END - START))
echo -e "${GREEN}Time taken: ${ELAPSED} seconds${NC}"

if [ $ELAPSED -le 2 ]; then
    echo -e "${GREEN}✓ Success! Fast shutdown with tini${NC}"
else
    echo -e "${RED}✗ Failed: Still taking too long${NC}"
fi

cleanup
cd ..
echo ""

echo "=========================================="
echo -e "${GREEN}All tests complete!${NC}"
echo "=========================================="
