#!/bin/sh

# Script to copy workflow files to the n8n data directory
# This makes them accessible inside the n8n container

# Text colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SOURCE_DIR="$(pwd)/services/n8n/workflows"
TARGET_DIR="/mnt/storage/n8n/workflows"

# Print header
echo -e "${YELLOW}===== Copying Homelab Monitoring Workflow Files =====${NC}"
echo "This script will copy the workflow files to the n8n data directory."
echo ""

# Check if source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
  echo -e "${RED}Error: Source directory not found: $SOURCE_DIR${NC}"
  echo "Please run this script from the homelab root directory."
  exit 1
fi

# Create target directory if it doesn't exist
if [ ! -d "$TARGET_DIR" ]; then
  echo "Creating target directory: $TARGET_DIR"
  mkdir -p "$TARGET_DIR"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}Directory created successfully.${NC}"
  else
    echo -e "${RED}Failed to create directory. Please create it manually.${NC}"
    echo "Command: mkdir -p $TARGET_DIR"
    exit 1
  fi
else
  echo -e "${GREEN}Target directory already exists: $TARGET_DIR${NC}"
fi

# Copy files
echo -e "${YELLOW}Copying workflow files...${NC}"
cp "$SOURCE_DIR"/*.json "$SOURCE_DIR"/*.md "$SOURCE_DIR"/*.sh "$TARGET_DIR"/
if [ $? -eq 0 ]; then
  echo -e "${GREEN}Files copied successfully.${NC}"
else
  echo -e "${RED}Failed to copy files.${NC}"
  exit 1
fi

# Set permissions
echo -e "${YELLOW}Setting file permissions...${NC}"
chmod +x "$TARGET_DIR"/*.sh
if [ $? -eq 0 ]; then
  echo -e "${GREEN}Permissions set successfully.${NC}"
else
  echo -e "${RED}Failed to set permissions.${NC}"
  exit 1
fi

echo ""
echo -e "${GREEN}All files have been copied to: $TARGET_DIR${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Run the installation script inside the n8n container:"
echo -e "   ${BLUE}docker exec -it n8n /bin/sh -c \"cd /home/node/.n8n/workflows && ./install-workflow.sh\"${NC}"
echo "2. Import the workflow in n8n"
echo "3. Configure the OpenRoute SMTP credentials"
echo "4. Test the workflow using the provided test scripts"