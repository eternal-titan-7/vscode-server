# 1. SYSTEM SETUP
FROM ubuntu:22.04

# 2. ENVIRONMENT SETUP
ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/root \
    PATH="/root/.local/bin:/usr/local/go/bin:${PATH}"

# 3. INSTALL SYSTEM & WAHA DEPENDENCIES
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git jq unzip ca-certificates \
    python3 python3-pip build-essential \
    # Chromium deps
    libvips-dev libnss3 libatk-bridge2.0-0 libxcomposite1 \
    libxdamage1 libxrandr2 libgbm1 libasound2 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 4. SCIENTIFIC STACK
RUN pip3 install --no-cache-dir numpy scipy

# 5. INSTALL GO
RUN curl -fsSL https://go.dev/dl/go1.22.0.linux-amd64.tar.gz | tar -C /usr/local -xz

# 6. INSTALL VS CODE (CODE-SERVER)
RUN curl -fsSL https://code-server.dev/install.sh | sh

# 7. INJECT THE ENGINE CORE
RUN cat <<EOF > /root/engine_core.py
import numpy as np
import time, logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s [FLY-ENGINE] %(message)s')

def stress_test():
    size = 64 
    A = np.random.rand(size, size)
    return np.mean(A)

def main_loop():
    logging.info("Monster Engine Active in /root...")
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

# 8. CREATE ENTRYPOINT
RUN echo '#!/bin/bash\n\
python3 /root/engine_core.py &\n\
code-server --bind-addr 0.0.0.0:${PORT:-10000} --auth none --disable-telemetry /root' > /entrypoint.sh && \
chmod +x /entrypoint.sh

# 9. RENDER CONFIGURATION
EXPOSE 10000

# Running as root
WORKDIR /root
CMD ["/entrypoint.sh"]
