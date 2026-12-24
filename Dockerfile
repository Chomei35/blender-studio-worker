FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG BLENDER_SERIES=5.2

# Permet au runtime GPU de RunPod d'injecter libcuda et libnvoptix (Cycles OptiX)
ENV NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# 1. Dependances minimales : SSH, FFmpeg et libs systeme requises par Blender headless
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    xz-utils \
    openssh-server \
    ffmpeg \
    python3 \
    libx11-6 \
    libxi6 \
    libxxf86vm1 \
    libxfixes3 \
    libxrender1 \
    libxkbcommon0 \
    libsm6 \
    libice6 \
    libgl1 \
    libglu1-mesa \
    libegl1 \
    libgomp1 \
    libfontconfig1 \
    libfreetype6 \
    && rm -rf /var/lib/apt/lists/*

# 2. Configuration SSH propre (cle publique uniquement, zero mot de passe)
RUN mkdir -p /run/sshd /root/.ssh \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config \
    && sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config

# 3. Telechargement automatique de la derniere version stable Blender 5.2.x LTS
RUN set -eux; \
    BASE_URL="https://download.blender.org/release/Blender${BLENDER_SERIES}/"; \
    TARBALL="$(curl -fsSL "$BASE_URL" | grep -oE "blender-${BLENDER_SERIES}\.[0-9]+-linux-x64\.tar\.xz" | sort -V | tail -n 1)"; \
    test -n "$TARBALL"; \
    echo "Installation de ${BASE_URL}${TARBALL}"; \
    curl -fL --retry 3 "${BASE_URL}${TARBALL}" -o /tmp/blender.tar.xz; \
    mkdir -p /opt/blender; \
    tar -xf /tmp/blender.tar.xz -C /opt/blender --strip-components=1; \
    rm -f /tmp/blender.tar.xz; \
    ln -s /opt/blender/blender /usr/local/bin/blender

# 4. Controle Red Team au build : prouve que Blender et FFmpeg tournent sans lib manquante
RUN blender --version && ffmpeg -version | head -n 1

COPY start.sh /start.sh
RUN chmod +x /start.sh

WORKDIR /workspace
EXPOSE 22

ENTRYPOINT ["/start.sh"]
