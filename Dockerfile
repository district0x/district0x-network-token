# Multi-stage build: ClojureScript (JDK 8 + leiningen) -> static files served by nginx.
FROM --platform=$BUILDPLATFORM clojure:temurin-8-lein AS build
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends nodejs npm git ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY project.clj ./
RUN lein deps
COPY . .
RUN lein less4j once && lein cljsbuild once min

FROM nginxinc/nginx-unprivileged:stable-alpine
COPY docker-builds/ui/nginx-default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/resources/public /usr/share/nginx/html
EXPOSE 8080
