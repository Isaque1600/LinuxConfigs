#!/bin/sh

# Define the rclone command
RCLONE_CMD="rclone mount oneDrive: ~/OneDrive --vfs-cache-mode minimal --daemon --allow-non-empty"
LOG_FILE="$HOME/mount_onedrive.log"

# Function to log messages
log_message() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Function to check internet connectivity
check_internet() {
  ping -q -c 1 -W 2 8.8.8.8 >/dev/null 2>&1
  return $?
}

if [ -d "$HOME/OneDrive" ]; then
  log_message "OneDrive folder exists."
else
  log_message "Creating OneDrive folder..."
  mkdir -p "$HOME/OneDrive"
fi


if mount | grep -q "OneDrive"; then
  log_message "OneDrive is already mounted."
  exit 0
fi

# Check for internet connectivity
if check_internet; then
  log_message "Internet connection detected. Attempting to mount OneDrive..."
  eval $RCLONE_CMD
  if [ $? -eq 0 ]; then
    log_message "OneDrive mounted successfully."
  else
    log_message "Failed to mount OneDrive."
    exit 1
  fi
else
  log_message "No internet connection. Cannot mount OneDrive."
  exit 1
fi

