FROM cypress/included:16.5.0

WORKDIR /e2e

ENV CYPRESS_INSTALL_BINARY=0

COPY package.json package-lock.json ./
RUN npm ci

ENTRYPOINT []

CMD ["npm", "test"]