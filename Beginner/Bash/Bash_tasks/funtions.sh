# Task: Check Even or Odd using a Function
# Objective:
# Create a function that checks whether a number is even or odd.

# Requirements

# Ask the user to enter a number.
# Create a function called check_number.
# The function should:
# Print "Even number" if the number is divisible by 2.
# Print "Odd number" otherwise.

#!/bin/bash

check_number() {
    if [ $(($1 % 2)) -eq 0 ]
    then
        echo "Even number"
    else
        echo "Odd number"
    fi
}

echo "Enter a number:"
read num

check_number $num