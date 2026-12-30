cd D:\pmobile\umkm_platform_api
@'
FROM dart:stable AS build
RUN dart pub global activate dart_frog_cli
ENV PATH="${PATH}:/root/.pub-cache/bin"
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart_frog build
WORKDIR /app/build
RUN dart pub get
RUN dart compile exe bin/server.dart -o bin/server

FROM debian:bookworm-slim AS runtime
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app/build/bin/server /app/bin/server
ENV PORT=8081
EXPOSE 8081
CMD ["/app/bin/server"]
'@ | Set-Content -Encoding ascii Dockerfile
Get-Content Dockerfile | Select-Object -First 4
git status -sb