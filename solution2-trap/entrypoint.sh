#!/bin/bash

# Start Redis in the background
redis-server &
PID=$!

# Cleanup function
cleanup() {
    echo "Shutting down gracefully..."
    kill -TERM "$PID"
    wait "$PID"
    echo "Cleanup complete!"
    exit 0
}

# Trap SIGTERM and SIGINT
trap cleanup SIGTERM SIGINT

# Wait for the Redis process
wait "$PID"
