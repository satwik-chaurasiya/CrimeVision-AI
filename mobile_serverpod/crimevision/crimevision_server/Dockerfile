# Build and run from mobile_serverpod/crimevision:
# docker build -f crimevision_server/Dockerfile .

FROM dart:stable

WORKDIR /app
COPY pubspec.lock .
COPY crimevision_server crimevision_server

RUN printf '%s\n' \
  'name: _' \
  'environment:' \
  '  sdk: ^3.12.2' \
  'workspace:' \
  '  - crimevision_server' \
  > pubspec.yaml

RUN dart pub get

WORKDIR /app/crimevision_server
RUN mkdir -p config web migrations

# Pre-warm native hook assets (argon2, relic_native, sqlite3) at build time
RUN dart build cli --target bin/main.dart --output /tmp/warmup_build && rm -rf /tmp/warmup_build

ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

ENTRYPOINT ["sh", "-c", "export SERVERPOD_API_SERVER_PORT=${PORT:-8080}; exec dart run bin/main.dart --mode=$runmode --server-id=$serverid --logging=$logging --role=$role --apply-migrations"]
