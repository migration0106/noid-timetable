FROM node:22-alpine
WORKDIR /app
COPY package.json server.js ./
COPY public ./public
# 호스팅 서비스가 PORT 를 넣어 주면 그 값을 써요. 없으면 3000.
ENV PORT=3000
EXPOSE 3000
HEALTHCHECK CMD wget -qO- "http://127.0.0.1:${PORT}/healthz" || exit 1
CMD ["node", "server.js"]
