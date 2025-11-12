#!/bin/bash

if [[ $2 == "tabs" ]]; then
	echo "Converting spaces to tabs in $1"
	find . -name "$1" -exec sed -i -r 's:  :\t:g' {} \;
elif [[ $2 == "spaces" ]]; then
	echo "Converting tabs to spaces in $1"
	find . -name "$1" -exec sed -i -r 's:\t:  :g' {} \;
else
	echo 'Usage: '`basename "$0"`' "*.ext" [tabs|spaces]'
	echo 'Converts files to tabs or spaces recursively'
fi
