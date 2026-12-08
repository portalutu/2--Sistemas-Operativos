#!/bin/bash
# Pass a city name as an argument, or default to automatic IP lookup
CITY="${1:-}"

clear
echo -e "\e[1;36mFetching weather data...\e[0m\n"

# Fetch terminal weather output
curl -s "wttr.in/${CITY}?0&M"

echo -e "\n\e[1;30mTip: Run with city parameter, e.g.: ./weather.sh Paris\e[0m"