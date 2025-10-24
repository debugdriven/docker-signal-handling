FROM redis:latest

# Install tini init system
RUN apt-get update && apt-get install -y tini && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /
RUN chmod +x /entrypoint.sh

# Use tini as the init system
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/entrypoint.sh"]
