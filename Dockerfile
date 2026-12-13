FROM node:20-alpine

WORKDIR /app

# Копируем бэкенд
COPY server/package.json ./server/
WORKDIR /app/server
RUN npm install --omit=dev

# Копируем код бэкенда и собранный фронтенд (он будет лежать в server/public)
COPY server ./
COPY server/public ./public

EXPOSE 80

CMD ["node", "index.js"]
