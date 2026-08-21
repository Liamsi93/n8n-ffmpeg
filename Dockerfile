FROM n8nio/n8n:1.121.3

USER root

RUN apk add --no-cache ffmpeg

USER node

RUN mkdir -p /home/node/.n8n/nodes \
    && cd /home/node/.n8n/nodes \
    && npm init -y \
    && npm install @canva/n8n-nodes-canva@0.1.7
