#!/bin/bash

# Hide cursor and restore terminal settings on exit
trap "echo -e '\e[?25h\e[0m'; stty echo; clear; exit 0" EXIT SIGINT SIGTERM

# Configure terminal: hide cursor, clear screen, disable canonical mode (instant input)
echo -e "\e[?25l"
stty -echo -icanon min 0 time 0
clear

# Get terminal dimensions
TERM_LINES=$(tput lines)
TERM_COLS=$(tput cols)

# Character set for the falling rain
CHARS="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$%&*+=:~"

# Initialize arrays for each column
declare -A col_y col_speed col_len

for (( c=1; c<=TERM_COLS; c++ )); do
    col_y[$c]=$(( RANDOM % TERM_LINES + 1 ))
    col_speed[$c]=$(( RANDOM % 2 + 1 ))
    col_len[$c]=$(( RANDOM % 10 + 5 ))
done

frame=0

while true; do
    # Check for user key press without blocking
    read -n 1 key
    if [[ "$key" == "x" || "$key" == "X" ]]; then
        break
    fi

    (( frame++ ))

    # Update columns
    for (( c=1; c<=TERM_COLS; c+=2 )); do
        # Move column based on its assigned speed
        if (( frame % col_speed[$c] != 0 )); then
            continue
        fi

        y=${col_y[$c]}
        len=${col_len[$c]}

        # Draw leading bright white character
        if (( y <= TERM_LINES )); then
            char=${CHARS:$(( RANDOM % ${#CHARS} )):1}
            echo -ne "\e[${y};${c}H\e[1;37m${char}"
        fi

        # Draw green trail character right behind the head
        trail_y=$(( y - 1 ))
        if (( trail_y > 0 && trail_y <= TERM_LINES )); then
            char=${CHARS:$(( RANDOM % ${#CHARS} )):1}
            echo -ne "\e[${trail_y};${c}H\e[0;32m${char}"
        fi

        # Clear the tail character behind the trail
        erase_y=$(( y - len ))
        if (( erase_y > 0 && erase_y <= TERM_LINES )); then
            echo -ne "\e[${erase_y};${c}H "
        fi

        # Advance vertical position
        (( col_y[$c]++ ))

        # Reset column once the entire stream passes off-screen
        if (( col_y[$c] - len > TERM_LINES )); then
            col_y[$c]=1
            col_speed[$c]=$(( RANDOM % 2 + 1 ))
            col_len[$c]=$(( RANDOM % 12 + 5 ))
        fi
    done

    # Control frame rate (~30 FPS)
    sleep 0.03
done