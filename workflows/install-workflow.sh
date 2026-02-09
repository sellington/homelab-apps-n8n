#!/bin/sh

# Installation script for homelab monitoring workflow
# This script helps set up the workflow in n8n by:
# 1. Creating necessary directories
# 2. Setting up the state file location
# 3. Providing instructions for importing the workflow

# Text colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STATE_FILE_DIR="/home/node/.n8n"
STATE_FILE_NAME="container-state.json"
WORKFLOW_FILE="homelab-monitoring-workflow.json"
N8N_URL="https://n8n.sellingtron.com"

# Print header
echo -e "${YELLOW}===== Homelab Monitoring Workflow Installation =====${NC}"
echo "This script will help set up the homelab monitoring workflow in n8n."
echo ""

# Check if running in n8n container
if [ "$(id -u -n)" != "node" ]; then
  echo -e "${YELLOW}Warning: This script should ideally be run inside the n8n container.${NC}"
  echo "You can run it with:"
  echo -e "${BLUE}docker exec -it n8n /bin/sh -c \"cd /opt/homelab/services/n8n/workflows && ./install-workflow.sh\"${NC}"
  echo ""
  read -p "Continue anyway? (y/n): " -n 1 -r
  echo
  if [ ! "$REPLY" = "y" ] && [ ! "$REPLY" = "Y" ]; then
    echo "Exiting."
    exit 0
  fi
fi

# Step 1: Create state file directory
echo -e "${YELLOW}Step 1: Setting up state file directory...${NC}"
if [ ! -d "$STATE_FILE_DIR" ]; then
  echo "Creating directory: $STATE_FILE_DIR"
  mkdir -p "$STATE_FILE_DIR"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}Directory created successfully.${NC}"
  else
    echo -e "${RED}Failed to create directory. Please create it manually.${NC}"
    echo "Command: mkdir -p $STATE_FILE_DIR"
  fi
else
  echo -e "${GREEN}Directory already exists: $STATE_FILE_DIR${NC}"
fi

# Step 2: Set permissions
echo -e "${YELLOW}Step 2: Setting permissions...${NC}"
if [ -d "$STATE_FILE_DIR" ]; then
  chmod 755 "$STATE_FILE_DIR"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}Permissions set successfully.${NC}"
  else
    echo -e "${RED}Failed to set permissions. Please set them manually.${NC}"
    echo "Command: chmod 755 $STATE_FILE_DIR"
  fi
fi

# Step 3: Create empty state file
echo -e "${YELLOW}Step 3: Creating empty state file...${NC}"
STATE_FILE_PATH="$STATE_FILE_DIR/$STATE_FILE_NAME"
if [ ! -f "$STATE_FILE_PATH" ]; then
  echo "{\"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%S.%3NZ")\", \"containers\": []}" > "$STATE_FILE_PATH"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}Empty state file created: $STATE_FILE_PATH${NC}"
  else
    echo -e "${RED}Failed to create state file. Please create it manually.${NC}"
    echo "Command: echo '{\"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%S.%3NZ")\", \"containers\": []}' > $STATE_FILE_PATH"
  fi
else
  echo -e "${YELLOW}State file already exists: $STATE_FILE_PATH${NC}"
  read -p "Would you like to reset it? (y/n): " -n 1 -r
  echo
  if [ "$REPLY" = "y" ] || [ "$REPLY" = "Y" ]; then
    echo "{\"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%S.%3NZ")\", \"containers\": []}" > "$STATE_FILE_PATH"
    echo -e "${GREEN}State file reset.${NC}"
  fi
fi

# Step 4: Set file permissions
if [ -f "$STATE_FILE_PATH" ]; then
  chmod 644 "$STATE_FILE_PATH"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}File permissions set successfully.${NC}"
  else
    echo -e "${RED}Failed to set file permissions. Please set them manually.${NC}"
    echo "Command: chmod 644 $STATE_FILE_PATH"
  fi
fi

# Step 5: Instructions for importing workflow
echo -e "\n${YELLOW}Step 5: Import the workflow into n8n${NC}"
echo -e "Please follow these steps to import the workflow:"
echo -e "1. Log in to your n8n instance at ${BLUE}$N8N_URL${NC}"
echo -e "2. Go to 'Workflows' in the main menu"
echo -e "3. Click 'Import from File'"
echo -e "4. Select the workflow file: ${BLUE}$WORKFLOW_FILE${NC}"
echo -e "5. Click 'Import' to add the workflow to your n8n instance"
echo ""

# Step 6: Configure SMTP credentials
echo -e "${YELLOW}Step 6: Configure SMTP credentials${NC}"
echo -e "Make sure to configure the OpenRoute SMTP credentials in n8n:"
echo -e "1. Go to 'Settings' > 'Credentials'"
echo -e "2. Click 'New' and select 'SMTP'"
echo -e "3. Enter your OpenRoute SMTP credentials"
echo -e "4. Save the credentials"
echo -e "5. Update the 'Send Email Report' node to use these credentials"
echo ""

# Step 7: Test the workflow
echo -e "${YELLOW}Step 7: Test the workflow${NC}"
echo -e "After importing the workflow, you can test it using the provided test scripts:"
echo -e "1. ${BLUE}./test-container-changes.sh${NC} - Tests container status change detection"
echo -e "2. ${BLUE}./test-update-detection.sh${NC} - Tests update detection"
echo ""

echo -e "${GREEN}Installation setup completed!${NC}"
echo -e "The workflow is now ready to be imported into n8n."
echo -e "After importing, activate the workflow to enable scheduled monitoring."