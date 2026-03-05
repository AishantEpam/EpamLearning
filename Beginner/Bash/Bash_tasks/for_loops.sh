# Task: Sum of Numbers from 1 to N

# Objective:
# Write a Bash script that:
# Asks the user to enter a number N.
# Uses a loop to calculate the sum of numbers from 1 to N.
# Prints the final sum.

#!/bin/bash
echo "Enter a number:"
read n

sum=0

for (( i=1; i<=n; i++ ))
do
    sum=$((sum + i))
done

echo "Sum = $sum"