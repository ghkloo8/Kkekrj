FROM ubuntu:22.04

ENV RESOLUTION=1920x1080
ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:0
ENV VNC_PASSWORD=secret123  # Changez ce mot de passe

# Installer les paquets nécessaires
RUN apt-get update && apt-get install -y --no-install-recommends \
    openbox \
    x11-xserver-utils \
    xvfb \
    firefox \
    novnc \
    websockify \
    x11vnc \
    wget \
    python3 \
    python3-pip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Configurer Openbox
RUN mkdir -p /root/.config/openbox \
    && echo "openbox-session &" > /root/.xinitrc

# Stocker le mot de passe VNC
RUN x11vnc -storepasswd $VNC_PASSWORD /root/.vnc/passwd

EXPOSE 80

# Démarrage du serveur X, Openbox, VNC et NoVNC
CMD ["bash", "-c", "\
  Xvfb :0 -screen 0 ${RESOLUTION}x24 & \
  openbox-session & \
  x11vnc -display :0 -rfbport 5900 -passwd $VNC_PASSWORD -forever -shared & \
  websockify --web=/usr/share/novnc/ $PORT localhost:5900 --disable_ssl \
"]
