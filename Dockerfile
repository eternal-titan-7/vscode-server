# 1. SYSTEM SETUP (Ubuntu 22.04)
FROM ubuntu:22.04

# 2. ENVIRONMENT
ENV DEBIAN_FRONTEND=noninteractive \
    LC_ALL=C.UTF-8 \
    LANG=C.UTF-8 \
    HOME=/home/coder \
    PATH="/home/coder/.local/bin:/usr/local/go/bin:${PATH}"

# 3. SYSTEM DEPENDENCIES (Optimized)
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git jq unzip ca-certificates \
    python3 python3-pip build-essential \
    # Chromium Dependencies
    libvips-dev libnss3 libatk-bridge2.0-0 libxcomposite1 \
    libxdamage1 libxrandr2 libgbm1 libasound2 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 4. SCIENTIFIC STACK (Lightweight)
RUN pip3 install --no-cache-dir numpy scipy

# 5. GO INSTALL
RUN curl -fsSL https://go.dev/dl/go1.22.0.linux-amd64.tar.gz | tar -C /usr/local -xz

# 6. VS CODE (CODE-SERVER)
RUN curl -fsSL https://code-server.dev/install.sh | sh

# 7. CREATE RENDER-SAFE USER
# We use 'coder' instead of 'root' to avoid CAP_SETFCAP permission errors
RUN useradd -m -s /bin/bash coder
WORKDIR /home/coder
USER coder

# 8. INJECT THE ENGINE (engine_core.py)
RUN cat <<EOF > /home/engine_core.py
import numpy as np
import time, logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s [ENGINE] %(message)s')

def stress_test():
    size = 64 
    A = np.random.rand(size, size)
    return np.mean(A)

def main_loop():
    logging.info("Render Monster Engine Active...")
    while True:
        try:
            val = stress_test()
            logging.info(f"Stability Index: {val:.6f}")
            time.sleep(300) 
        except Exception as e:
            logging.error(f"Error: {e}")
            time.sleep(60)

if __name__ == "__main__":
    main_loop()
EOF

# 9. EXECUTION SCRIPT (entrypoint.sh)
# Note: We use PORT 10000 for Render default
RUN echo '#!/bin/bash\n\
python3 /home/engine_core.py &\n\
code-server --bind-addr 0.0.0.0:${PORT:-10000} --auth none --disable-telemetry /home/coder' > /entrypoint.sh && \
chmod +x /entrypoint.sh

EXPOSE 10000

CMD ["/entrypoint.sh"]
