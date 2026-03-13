FROM node:20-bookworm-slim

ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=8080 \
    SERVE_UI=true \
    PAPERCLIP_HOME=/paperclip \
    PAPERCLIP_INSTANCE_ID=default

RUN npm install -g paperclipai@latest \
    && npm cache clean --force

WORKDIR /app

EXPOSE 8080

CMD ["sh", "-ec", "mkdir -p \"$PAPERCLIP_HOME\" && paperclipai onboard --yes -d \"$PAPERCLIP_HOME\" && exec paperclipai run -d \"$PAPERCLIP_HOME\""]
