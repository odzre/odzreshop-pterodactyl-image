FROM node:20-bullseye-slim

LABEL author="ODZRESHOP" maintainer="support@odzreshop.com"

# Install dependencies required by the banner and standard Node processes
RUN apt-get update -y \
    && apt-get install -y curl ca-certificates openssl git tar sqlite3 fontconfig tzdata iproute2 procps bc \
    && useradd -d /home/container -m container

# Setup container user
USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

# Copy our custom entrypoint
COPY --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/bin/bash", "/entrypoint.sh"] 
