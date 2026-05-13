# ──────────────────────────────────────────────────────────────────────
#  Smart Campus / JaCaMo - portable runner
#  Build:  docker build -t icampus .
#  Run:    docker run --rm -p 3272:3272 -p 3273:3273 icampus
# ──────────────────────────────────────────────────────────────────────
#
#  The image bundles Java 17 and Gradle. The first build downloads all
#  the JaCaMo and Jason dependencies (~150 MB).
#
#  Logging note: Jason's default log handler depends on the MAS Console
#  Swing window. In a headless container that window cannot open, so we
#  override the logging configuration with logging.properties to route
#  every agent .print() to stdout instead.
#
#  Ports note: JaCaMo runs a web Mind Inspector on 3272 and a CArtAgO
#  HTTP server on 3273. Use the -p flags above to make them reachable at
#  http://localhost:3272 and http://localhost:3273 from your host.
# ──────────────────────────────────────────────────────────────────────

FROM gradle:8.10-jdk17

WORKDIR /app
COPY . /app

# Headless + custom logging config (replaces the broken Swing log handler).
ENV JAVA_TOOL_OPTIONS="-Djava.awt.headless=true -Djava.util.logging.config.file=/app/logging.properties"

# Document the ports the container listens on.
EXPOSE 3272 3273

# Warm the dependency cache (no Java sources, so this just downloads jars).
RUN gradle --no-daemon --no-configuration-cache build -x test || true

CMD ["gradle", "--no-daemon", "--no-configuration-cache", "runMas"]
