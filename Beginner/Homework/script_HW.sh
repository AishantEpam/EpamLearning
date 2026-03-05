# Scenario

# A Linux server application stores logs in a folder called logs/.
# After 1 month, the folder becomes full.
# We need a simple Bash script that:
# Finds log files older than 30 days.
# Takes 80% of those files.
# Compresses them into a zip file.
# Moves the zip file to another filesystem called archive_logs.

#!/bin/bash

# path of logs
log_path="./logs"

# archive folder
archive_path="./archive_logs"

# create archive folder if it does not exist
mkdir  $archive_path

echo "Finding logs older than 30 days..."

# get list of old files
old_files=$(find $log_path -type f -mtime +30)

# count total files
total=$(echo "$old_files" | wc -l)

echo "Total old files: $total"

# calculate 80%
delete_count=$((total * 80 / 100))

echo "Taking $delete_count files for archiving"

# get first 80% files
files_to_archive=$(echo "$old_files" | head -n $delete_count)

# create zip archive
zip logs_archive.zip $files_to_archive

# move zip to archive folder
mv logs_archive.zip $archive_path

# remove archived files
rm $files_to_archive

echo "Old logs archived and cleaned."