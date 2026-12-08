#!/bin/bash

# Initialize board array (1-9)
board=("1" "2" "3" "4" "5" "6" "7" "8" "9")
current_player="X"

# Display the game board
draw_board() {
    clear
    echo "=== TIC-TAC-TOE ==="
    echo " Player: X  |  Computer: O"
    echo ""
    echo "     |     |     "
    echo "  ${board[0]}  |  ${board[1]}  |  ${board[2]}  "
    echo "_____|_____|_____"
    echo "     |     |     "
    echo "  ${board[3]}  |  ${board[4]}  |  ${board[5]}  "
    echo "_____|_____|_____"
    echo "     |     |     "
    echo "  ${board[6]}  |  ${board[7]}  |  ${board[8]}  "
    echo "     |     |     "
    echo ""
}

# Check winning combinations
check_win() {
    local p=$1
    local wins=(
        "0 1 2" "3 4 5" "6 7 8" # Rows
        "0 3 6" "1 4 7" "2 5 8" # Columns
        "0 4 8" "2 4 6"         # Diagonals
    )

    for combo in "${wins[@]}"; do
        read -r a b c <<< "$combo"
        if [[ "${board[$a]}" == "$p" && "${board[$b]}" == "$p" && "${board[$c]}" == "$p" ]]; then
            return 0 # Win detected
        fi
    done
    return 1 # No win
}

# Check if the board is full (Draw)
check_draw() {
    for cell in "${board[@]}"; do
        if [[ "$cell" =~ ^[1-9]$ ]]; then
            return 1 # Available spot found
        fi
    done
    return 0 # Board is full
}

# Computer turn logic
computer_turn() {
    echo "Computer is thinking..."
    sleep 1

    # Get all available cell indexes
    local available=()
    for i in "${!board[@]}"; do
        if [[ "${board[$i]}" =~ ^[1-9]$ ]]; then
            available+=("$i")
        fi
    done

    # Choose a random available spot
    local random_index=$(( RANDOM % ${#available[@]} ))
    local choice=${available[$random_index]}
    board[$choice]="O"
}

# Main Game Loop
while true; do
    draw_board

    # Check for game end conditions from previous turn
    if check_win "X"; then
        echo "🎉 Congratulations! You (X) win!"
        exit 0
    elif check_win "O"; then
        echo "💻 Game Over! Computer (O) wins!"
        exit 0
    elif check_draw; then
        echo "🤝 It's a draw!"
        exit 0
    fi

    # Handle turns
    if [[ "$current_player" == "X" ]]; then
        read -p "Your turn (X). Choose a position (1-9): " move

        # Validate input
        if ! [[ "$move" =~ ^[1-9]$ ]]; then
            echo "Invalid input! Please enter a number between 1 and 9."
            sleep 1.5
            continue
        fi

        index=$((move - 1))

        if [[ "${board[$index]}" == "X" || "${board[$index]}" == "O" ]]; then
            echo "Spot already taken! Choose another spot."
            sleep 1.5
            continue
        fi

        board[$index]="X"
        current_player="O"
    else
        computer_turn
        current_player="X"
    fi
done