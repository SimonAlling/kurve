FROM node:24.10.0-alpine3.22

WORKDIR /app

COPY package.json package-lock.json ./
COPY elm-tooling.json .
RUN npm ci

COPY elm.json .
COPY elm-watch.json .
COPY elm-watch-postprocess.js .
COPY tsconfig.json .
COPY review review
COPY tools/ScenarioInOriginalGame tools/ScenarioInOriginalGame
COPY tools/CompareWithOriginal tools/CompareWithOriginal
COPY tools/BenchmarkFround tools/BenchmarkFround
COPY tests tests
COPY src src
RUN npm run check-formatting
RUN npm run review
RUN npm run build
RUN npm run build:scenario-in-original-game
RUN npm run build:compare-with-original
RUN npm test
