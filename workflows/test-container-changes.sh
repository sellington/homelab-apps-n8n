#!/bin/sh

# Test script for homelab monitoring workflow
# This script helps test the container status change detection by:
# 1. Starting a test container
# 2. Stopping the test container
# 3. Removing the test container

# Configuration
TEST_CONTAINER_NAME="homelab-monitor-test"
TEST_IMAGE="nginx:latest"

# Text colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to check if container exists
container_exists() {
  docker ps -a --format '{{.Names}}' | grep -q "^${TEST_CONTAINER_NAME}$"
  return $?
}

# Function to check if container is running
container_running() {
  docker ps --format '{{.Names}}' | grep -q "^${TEST_CONTAINER_NAME}$"
  return $?
}

# Print header
echo -e "${YELLOW}===== Homelab Monitoring Workflow Test Script =====${NC}"
echo "This script will create, stop, and remove a test container to help"
echo "verify the container status change detection in the monitoring workflow."
echo ""

# Check if Docker is available
if ! command -v docker &> /dev/null; then
  echo -e "${RED}Error: Docker is not installed or not in PATH${NC}"
  exit 1
fi

# Check if test container already exists
if container_exists; then
  echo -e "${YELLOW}Test container '${TEST_CONTAINER_NAME}' already exists.${NC}"
  
  # Check if it's running
  if container_running; then
    echo "Container is currently running."
  else
    echo "Container is currently stopped."
  fi
  
  # Ask to remove it
  read -p "Would you like to remove it and start fresh? (y/n): " -n 1 -r
  echo
  if [ "$REPLY" = "y" ] || [ "$REPLY" = "Y" ]; then
    echo "Removing existing container..."
    docker rm -f ${TEST_CONTAINER_NAME} > /dev/null 2>&1
    echo -e "${GREEN}Container removed.${NC}"
  else
    echo "Exiting without changes."
    exit 0
  fi
fi

echo ""
echo -e "${YELLOW}Test Procedure:${NC}"
echo "1. Create and start test container"
echo "2. Run the n8n workflow manually to detect the new container"
echo "3. Stop the test container"
echo "4. Run the workflow again to detect the stopped container"
echo "5. Remove the test container"
echo "6. Run the workflow again to detect the removed container"
echo ""

# Step 1: Create and start test container
echo -e "${YELLOW}Step 1: Creating and starting test container...${NC}"
docker run -d --name ${TEST_CONTAINER_NAME} ${TEST_IMAGE} > /dev/null 2>&1

if container_running; then
  echo -e "${GREEN}Test container '${TEST_CONTAINER_NAME}' created and running.${NC}"
  echo "Container details:"
  docker ps --filter "name=${TEST_CONTAINER_NAME}" --format "ID: {{.ID}}\nName: {{.Names}}\nImage: {{.Image}}\nStatus: {{.Status}}\n"
else
  echo -e "${RED}Failed to create and start test container.${NC}"
  exit 1
fi

echo ""
echo -e "${YELLOW}Action required:${NC} Run the n8n workflow manually now to detect the new container."
read -p "Press Enter after running the workflow..." -s
echo ""

# Step 2: Stop the test container
echo -e "${YELLOW}Step 2: Stopping test container...${NC}"
docker stop ${TEST_CONTAINER_NAME} > /dev/null 2>&1

if ! container_running; then
  echo -e "${GREEN}Test container '${TEST_CONTAINER_NAME}' stopped.${NC}"
  echo "Container details:"
  docker ps -a --filter "name=${TEST_CONTAINER_NAME}" --format "ID: {{.ID}}\nName: {{.Names}}\nImage: {{.Image}}\nStatus: {{.Status}}\n"
else
  echo -e "${RED}Failed to stop test container.${NC}"
  exit 1
fi

echo ""
echo -e "${YELLOW}Action required:${NC} Run the n8n workflow manually now to detect the stopped container."
read -p "Press Enter after running the workflow..." -s
echo ""

# Step 3: Remove the test container
echo -e "${YELLOW}Step 3: Removing test container...${NC}"
docker rm ${TEST_CONTAINER_NAME} > /dev/null 2>&1

if ! container_exists; then
  echo -e "${GREEN}Test container '${TEST_CONTAINER_NAME}' removed.${NC}"
else
  echo -e "${RED}Failed to remove test container.${NC}"
  exit 1
fi

echo ""
echo -e "${YELLOW}Action required:${NC} Run the n8n workflow manually one more time to detect the removed container."
read -p "Press Enter after running the workflow..." -s
echo ""

echo -e "${GREEN}Test procedure completed successfully.${NC}"
echo "Check your email reports to verify that the workflow correctly detected:"
echo "1. New container in the first run"
echo "2. Stopped container in the second run"
echo "3. Removed container in the third run"
echo ""
echo "If all status changes were detected correctly, the workflow is functioning as expected."