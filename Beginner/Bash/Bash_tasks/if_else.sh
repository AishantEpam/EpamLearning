
# Task 1: Number Sign Checker

# Objective: Check whether a number is positive, negative, or zero.

# Requirements
# Ask the user to enter a number.
# Use if, elif, else.
# Logic
# If number > 0 → Positive
# If number < 0 → Negative
# Else → Zero

#!/bin/bash

echo "Enter a number:"
read num

if [ $num -gt 0 ]
then
    echo "Positive number"
elif [ $num -lt 0 ]
then
    echo "Negative number"
else
    echo "Zero"
fi