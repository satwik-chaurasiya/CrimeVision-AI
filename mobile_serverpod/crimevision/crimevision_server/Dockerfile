# Build from the project root with:
# docker build -f crimevision_server/Dockerfile .

# Build stage
FROM dart:stable AS build

# Create a minimal workspace that preserves locked server dependency versions.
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

# Compile the server executable.
WORKDIR /app/crimevision_server
RUN dart build cli --target bin/main.dart --output build
RUN mv build/bundle/bin/main build/bundle/bin/server

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:latest
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable and native libraries
COPY --from=build /app/crimevision_server/build/bundle/ ./

# Copy configuration files and resources
COPY --from=build /app/crimevision_server/config/ config/
COPY --from=build /app/crimevision_server/web/ web/
COPY --from=build /app/crimevision_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/crimevision_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command (honors cloud provider $PORT and auto-applies migrations)
ENTRYPOINT ["sh", "-c", "export SERVERPOD_API_SERVER_PORT=${PORT:-8080}; exec ./bin/server --mode=$runmode --server-id=$serverid --logging=$logging --role=$role --apply-migrations"]
