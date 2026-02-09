# Homelab Infrastructure Monitoring Workflow

This workflow monitors your homelab infrastructure, checking for container updates, tracking container status changes, and sending reports via email three times a day.

## Features

- **Scheduled Monitoring**: Runs automatically at 10:00 AM, 5:30 PM, and 9:30 PM daily
- **Manual Trigger**: Allows ad-hoc execution for testing and immediate reporting
- **Container Status Tracking**: Detects containers that have stopped or started since the last report
- **Update Checking**: Compares current container image versions with latest available on Docker Hub
- **HTML Email Reports**: Sends beautifully formatted reports with clear status indicators
- **State Persistence**: Maintains container state between runs to track changes

## Prerequisites

1. n8n instance running at https://n8n.sellingtron.com
2. OpenRoute SMTP credentials configured in n8n
3. Access to the containers API service

## Installation

### Import the Workflow

1. Log in to your n8n instance
2. Go to "Workflows" in the main menu
3. Click "Import from File" or "Import from URL"
4. Select the `homelab-monitoring-workflow.json` file or provide its URL
5. Click "Import" to add the workflow to your n8n instance

### Configure Credentials

1. Go to the "Send Email Report" node
2. Configure the SMTP credentials for OpenRoute if not already set up:
   - Host: (Your OpenRoute SMTP host)
   - Port: (Your OpenRoute SMTP port)
   - User: (Your OpenRoute SMTP username)
   - Password: (Your OpenRoute SMTP password)
   - SSL/TLS: (Based on your OpenRoute configuration)

### Verify File Paths

1. Check the "Load Previous State" and "Save Current State" nodes
2. Ensure the file paths are correct and n8n has write permissions to these locations
3. Default path is `/home/node/.n8n/container-state.json`
4. You can use the provided scripts to set up the workflow:

   a. First, copy the workflow files to the n8n data directory:
   ```
   ./services/n8n/copy-workflow-files.sh
   ```

   b. Then, run the installation script inside the n8n container:
   ```
   docker exec -it n8n /bin/sh -c "cd /home/node/.n8n/workflows && ./install-workflow.sh"
   ```

## Usage

### Manual Execution

1. Go to the workflow in n8n
2. Click "Execute Workflow" to run it manually
3. Check your email for the report

### Testing with Test Scripts

The workflow comes with two test scripts to help verify its functionality:

1. **Container Status Change Test**
   ```
   docker exec -it n8n /bin/sh -c "cd /home/node/.n8n/workflows && ./test-container-changes.sh"
   ```
   This script creates, stops, and removes a test container to verify that the workflow correctly detects container status changes.

2. **Update Detection Test**
   ```
   docker exec -it n8n /bin/sh -c "cd /home/node/.n8n/workflows && ./test-update-detection.sh"
   ```
   This script creates a container with an older version of an image to verify that the workflow correctly detects available updates.

### Scheduled Execution

The workflow is configured to run automatically at:
- 10:00 AM (Morning check)
- 5:30 PM (Evening check)
- 9:30 PM (Night check)

To enable scheduled execution:
1. Open the workflow
2. Click "Activate" in the top-right corner
3. The workflow will now run at the scheduled times

## Troubleshooting

### Common Issues

1. **Email Delivery Issues**
   - Check OpenRoute SMTP credentials
   - Verify email formatting

2. **Container API Issues**
   - Ensure the containers API is accessible
   - Check for any network issues

3. **Docker Hub API Issues**
   - If encountering rate limiting, adjust the batch size in the "Prepare Update Checks" node
   - Check for any changes to the Docker Hub API

4. **State Storage Issues**
   - Verify file permissions for the state file
   - If the state file becomes corrupted, delete it and let the workflow create a new one

## Customization

### Modify Email Recipients

1. Go to the "Send Email Report" node
2. Update the "To Email" field with the desired email address(es)

### Change Schedule Times

1. Go to each "Schedule" trigger node
2. Update the time settings as needed
3. Ensure the timezone is set correctly (America/Los_Angeles)

### Adjust Update Checking

1. Go to the "Prepare Update Checks" node
2. Modify the batch size to control how many containers are checked in parallel
3. Go to the "Process Update Results" node to customize the version comparison logic

## Maintenance

Regularly check the workflow execution history to ensure it's running correctly. Monitor for any errors or issues in the logs.