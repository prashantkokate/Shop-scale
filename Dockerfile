# Use Node.js 22
FROM node:22-bookworm-slim

# Set working directory
WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install production dependencies only
RUN npm ci --omit=dev

# Copy backend source code
COPY . .

# Backend port
EXPOSE 4001

# Start backend application
CMD ["node", "server.js"]