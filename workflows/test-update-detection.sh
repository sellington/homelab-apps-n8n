#!/bin/sh

# Test script for homelab monitoring workflow update detection
# This script helps test the container update detection by:
# 1. Creating a test container with an older version of an image
# 2. Running the workflow to detect available updates

# Configuration
TEST_CONTAINER_NAME="homelab-monitor-update-test"
TEST_IMAGE="nginx:1.20.0"  # Older version of nginx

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
echo -e "${YELLOW}===== Homelab Monitoring Update Detection Test Script =====${NC}"
echo "This script will create a test container with an older version of nginx"
echo "to help verify the update detection in the monitoring workflow."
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
echo "1. Pull the older nginx image (${TEST_IMAGE})"
echo "2. Create and start test container with the older image"
echo "3. Run the n8n workflow manually to detect the update availability"
echo "4. Clean up the test container"
echo ""

# Step 1: Pull the older image
echo -e "${YELLOW}Step 1: Pulling older nginx image (${TEST_IMAGE})...${NC}"
docker pull ${TEST_IMAGE} > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo -e "${GREEN}Successfully pulled ${TEST_IMAGE}${NC}"
else
  echo -e "${RED}Failed to pull ${TEST_IMAGE}${NC}"
  exit 1
fi

# Step 2: Create and start test container
echo -e "${YELLOW}Step 2: Creating and starting test container with older image...${NC}"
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
echo -e "${YELLOW}Action required:${NC} Run the n8n workflow manually now to detect the update availability."
echo "The workflow should detect that ${TEST_IMAGE} has a newer version available."
read -p "Press Enter after running the workflow..." -s
echo ""

# Step 3: Clean up
echo -e "${YELLOW}Step 3: Cleaning up test container...${NC}"
read -p "Would you like to remove the test container now? (y/n): " -n 1 -r
echo
if [ "$REPLY" = "y" ] || [ "$REPLY" = "Y" ]; then
  echo "Removing test container..."
  docker rm -f ${TEST_CONTAINER_NAME} > /dev/null 2>&1
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}Test container removed.${NC}"
  else
    echo -e "${RED}Failed to remove test container.${NC}"
  fi
else
  echo "Leaving test container running."
fi

echo ""
echo -e "${GREEN}Test procedure completed.${NC}"
echo "Check your email report to verify that the workflow correctly detected:"
echo "1. The container '${TEST_CONTAINER_NAME}' is running an older version (${TEST_IMAGE})"
echo "2. There is a newer version available for this image"
echo ""
echo "If the update was detected correctly, the workflow's update checking functionality is working as expected."