#!/bin/bash

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-script"
SCRIPT_NAME=$(echo $0 | cut -d "." -f1)
LOGS_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log"

mkdir -p $LOGS_FOLDER
echo "script execution started at: $(date)"


if [ $USERID -ne 0 ]; then
    echo "Please run the script as root user"
    exit 1
fi

VALIDATE() {
    if [ $1 -ne 0 ]; then 
        echo -e "$R ERROR: $2 INSTALLATION FAILED $N"
        exit 1
    else
        echo -e  "$G SUCCESS: $2 INSTALLATION SUCCESSFUL $N"
    fi
}

file_path=/home/ec2-user/source.log

if [ ! -d $file_path ]; then
    echo -e " $R ERROR $N :Path doesn't exist "
    exit 1
fi

file_system=$(find $file_path -name "*.log" -mtime +14) 

while IFS= read -r file
do
    echo "Files to delete is : $file"
    rm -rf $file
    echo "Files are deleted : $file"
done <<< $file_system