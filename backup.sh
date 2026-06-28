#!/bin/bash

USERID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOG_FOLDER="/var/log/shell-script"
SCRIPT_NAME=$(echo "$0" | cut -d "." -f1)
LOG_FILE="$LOG_FOLDER/backend.log"

mkdir -p $LOG_FOLDER

SOURCE_DIR="/home/ec2-user/source.log"
DEST_DIR="/home/ec2-user/backup.log"

# Check root user
if [ $USERID -ne 0 ]; then
    echo -e "${R}ERROR: Please run the script as root user${N}"
    exit 1
fi

# Check source directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo -e "${R}ERROR: Source directory doesn't exist${N}"
    exit 1
fi

# Create destination directory if it doesn't exist
mkdir -p "$DEST_DIR"

# Find log files older than 14 days
FILES=$(find "$SOURCE_DIR" -name "*.log" -mtime +14)

# Check whether any files are found
if [ -z "$FILES" ]; then
    echo -e "$Y No log files older than 14 days found. $N"
    exit 0
fi

# Create zip file name
ZIP_FILE="$DEST_DIR/logs-$(date +%F-%H-%M-%S).zip"

echo "Creating backup..."

# Zip the files
echo "$FILES" | zip -@ "$ZIP_FILE"

if [ $? -ne 0 ]; then
    echo -e "${R}ERROR: Failed to create zip file${N}"
    exit 1
fi

echo -e "${G}Backup created successfully:${N} $ZIP_FILE"

# Delete old log files
while IFS= read -r file
do
    [ -z "$file" ] && continue

    rm -f "$file"

    if [ $? -eq 0 ]; then
        echo -e "${G}Deleted:${N} $file"
    else
        echo -e "${R}Failed to delete:${N} $file"
    fi

done <<< "$FILES"

echo -e "${G}Backup process completed successfully.${N}"