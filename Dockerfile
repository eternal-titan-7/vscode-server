FROM codercom/code-server:4.91.1

USER root

# Set environment variables to avoid interactive prompts and fix Locales
ENV DEBIAN_FRONTEND=noninteractive \
    LC_ALL=C.UTF-8 \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1

# Install dependencies 
# These include Chromium for headless browser work and libvips for image processing
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    git \
    python3 \
    python3-pip \
    libvips-dev \
    # Chromium dependencies
    libnss3 \
    libatk-bridge2.0-0 \
    libxcomposite1 \
    libxdamage1 \
    libxrandr2 \
    libgbm1 \
    libasound2 \
    libpangocairo-1.0-0 \
    libxshmfence1 \
    fonts-liberation \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 4. Optional: Install Go
RUN curl -fsSL https://go.dev/dl/go1.22.0.linux-amd64.tar.gz | tar -C /usr/local -xz
ENV PATH=$PATH:/usr/local/go/bin

# 5. Setup the VS Code environment
USER coder
WORKDIR /home/coder

# Install useful VS Code extensions
RUN code-server --install-extension ms-python.python \
    && code-server --install-extension golang.go

# 6. Expose the port Render expects (Render uses the PORT env var)
EXPOSE 8080

# Start VS Code without password for easy access (Secure it with Render's secret headers if needed)
CMD ["sh", "-c", "code-server --bind-addr 0.0.0.0:8080 --auth none ./"]
