# Why Your Docker Containers Take 10 Seconds to Stop (And How to Fix It)

Code examples from the Debug Driven video on Docker signal handling in bash scripts.

## The Problem

When you run a bash script as your Docker container's entrypoint, Docker may take up to 10 seconds to stop the container. This happens because bash doesn't forward signals to child processes by default.

## Repository Structure

```
.
├── problem-demo/      # Demonstrates the 10-second timeout issue
├── solution1-exec/    # Fix using 'exec' command
├── solution2-trap/    # Fix using bash 'trap' for custom cleanup
├── solution3-tini/    # Production-grade fix using tini init system
└── test-all.sh        # Automated test script for all solutions
```

## Depdendencies

You will need to make sure you have docker installed as well as redis-cli.

## Quick Start

### Problem Demo (10-second timeout)

```bash
cd problem-demo
docker build -t signal-demo-problem .
docker run -d --name demo -p 6379:6379 signal-demo-problem

# Test that it's running
redis-cli ping  # Should return PONG

# Check which process is PID 1 (shows bash)
docker exec demo ls -l /proc/1/exe

# Stop the container (takes 10 seconds)
time docker stop demo

# Cleanup
docker rm demo
```

### Solution 1: Using `exec`

The simplest fix - just add `exec` before your command:

```bash
cd solution1-exec
docker build -t signal-demo-exec .
docker run -d --name demo -p 6379:6379 signal-demo-exec

# Check which process is PID 1 (shows redis-server)
docker exec demo ls -l /proc/1/exe

# Stop the container (instant!)
time docker stop demo

# Cleanup
docker rm demo
```

### Solution 2: Using `trap`

For when you need custom cleanup logic:

```bash
cd solution2-trap
docker build -t signal-demo-trap .
docker run -d --name demo -p 6379:6379 signal-demo-trap

# Stop and check cleanup messages
docker stop demo
docker logs demo  # Shows "Shutting down gracefully..." and "Cleanup complete!"

# Cleanup
docker rm demo
```

### Solution 3: Using `tini`

Production-grade init system:

```bash
cd solution3-tini
docker build -t signal-demo-tini .
docker run -d --name demo -p 6379:6379 signal-demo-tini

# Check which process is PID 1 (shows tini)
docker exec demo cat /proc/1/cmdline | tr '\0' ' ' && echo

# Stop the container (instant!)
time docker stop demo

# Cleanup
docker rm demo
```

## Test All Solutions

Run the automated test script to verify all solutions:

```bash
chmod +x test-all.sh
./test-all.sh
```

This will test all four demos and show you the shutdown times.

## What You'll Learn

- Why bash doesn't forward signals to child processes
- How Docker's stop command works (SIGTERM → 10s timeout → SIGKILL)
- Three different ways to fix signal handling
- When to use each solution

## Files in Each Demo

Each demo directory contains:
- `Dockerfile` - Container image definition
- `entrypoint.sh` - The bash script that runs in the container

## Additional Resources

- [Docker best practices](https://docs.docker.com/develop/dev-best-practices/)
- [Tini GitHub repository](https://github.com/krallin/tini)
- [Bash trap builtin](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-trap)
- [Linux signals manual](https://man7.org/linux/man-pages/man7/signal.7.html)

## Watch the Video

[Why Your Docker Containers Take 10 Seconds to Stop (And How to Fix It)](https://youtu.be/Xb4pBKLxE3I)


---

**Debug Driven** • Practical tech for curious minds
