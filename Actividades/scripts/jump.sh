#!/bin/bash
trap "echo -e '\e[?25h\e[0m'; clear; exit 0" SIGINT SIGTERM
echo -e "\e[?25l"
clear

lines=$(tput lines)
cols=$(tput cols)
cx=$(( cols / 2 ))
cy=$(( lines / 2 ))

num_stars=60
declare -A sx sy idx idy

reset_star() {
    local i=$1
    sx[$i]=$cx
    sy[$i]=$cy
    # Generate random direction away from center
    dx=$(( (RANDOM % 200 - 100) ))
    dy=$(( (RANDOM % 200 - 100) ))
    [[ $dx -eq 0 && $dy -eq 0 ]] && dx=1
    idx[$i]=$dx
    idy[$i]=$dy
}

for ((i=0; i<num_stars; i++)); do reset_star $i; done

while true; do
    for ((i=0; i<num_stars; i++)); do
        # Clear old position
        x=${sx[$i]}
        y=${sy[$i]}
        if (( x >= 1 && x <= cols && y >= 1 && y <= lines )); then
            echo -ne "\e[${y};${x}H "
        fi

        # Update position with exponential speed up
        sx[$i]=$(( sx[$i] + idx[$i] / 15 ))
        sy[$i]=$(( sy[$i] + idy[$i] / 30 ))

        nx=${sx[$i]}
        ny=${sy[$i]}

        # Draw at new position or reset if off-screen
        if (( nx >= 1 && nx <= cols && ny >= 1 && ny <= lines )); then
            echo -ne "\e[${ny};${nx}H\e[1;37m.\e[0m"
        else
            reset_star $i
        fi
    done
    sleep 0.02
done