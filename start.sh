#!/bin/bash

# Starts the server and exits when the servers stops.
#
# The script will send the exit command to the server on SIGTERM to
# have the server save and exit gracefully before the script exits.
#
# After starting the server, the script tails the main log to
# display the server output in the container log.

# Configuration
VSPATH="/home/vintagestory/server"
SCREENNAME="vintagestory_server"
DATAPATH="/data"

# Handles gracefully shutting down the server on SIGTERM
graceful_shutdown() {
    echo "Shutting down server"
    screen -p 0 -S "$SCREENNAME" -X eval 'stuff "/stop"\015';
    while screen -r "$SCREENNAME" -p 0 -Q select . > /dev/null; do
        sleep 1
    done
    exit 0
}
trap 'graceful_shutdown' SIGTERM

# Starts the server
echo "Starting server"
cd "$VSPATH"
screen -h 1024 -dmS "$SCREENNAME" dotnet VintagestoryServer.dll --dataPath "$DATAPATH"

# Wait for the main log to be created
while ! [ -f "$DATAPATH/Logs/server-main.log" ]; do
    sleep 1
done

# Tail the main log to stdout
tail -F "$DATAPATH/Logs/server-main.log" &

# Sit here until the server stops or a SIGTERM is received
while screen -r "$SCREENNAME" -p 0 -Q select . > /dev/null; do
    sleep 1
done
