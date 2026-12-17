const http = require("node:http");
const os = require("node:os");

const PORT = Number(process.env.PORT || 3000);
const VERSION = process.env.APP_VERSION || "1.0.0";
const ENVIRONMENT = process.env.NODE_ENV || "development";

function createServer() {
  const startedAt = Date.now();
  let requestCount = 0;

  return http.createServer((req, res) => {
    requestCount++;

    const path = req.url.split("?")[0];

    res.setHeader("Content-Type", "application/json");
    res.setHeader("X-Content-Type-Options", "nosniff");
    res.setHeader("Cache-Control", "no-store");

    function respond(status, data) {
      res.writeHead(status);
      res.end(JSON.stringify(data));
    }

    if (req.method !== "GET") {
      res.setHeader("Allow", "GET");
      return respond(405, {
        error: "Method not allowed"
      });
    }

    switch (path) {
      case "/":
        return respond(200, {
          application: "DevOps Demo API",
          version: VERSION,
          environment: ENVIRONMENT
        });

      case "/health":
        return respond(200, {
          status: "healthy",
          timestamp: new Date().toISOString()
        });

      case "/ready":
        return respond(200, {
          status: "ready"
        });

      case "/api/info":
        return respond(200, {
          application: "DevOps Demo API",
          version: VERSION,
          environment: ENVIRONMENT,
          uptime_seconds: Math.floor(
            (Date.now() - startedAt) / 1000
          )
        });

      case "/metrics":
        res.setHeader(
          "Content-Type",
          "text/plain; version=0.0.4; charset=utf-8"
        );

        res.writeHead(200);

        return res.end([
          "# HELP app_http_requests_total Total HTTP requests",
          "# TYPE app_http_requests_total counter",
          `app_http_requests_total ${requestCount}`,
          "# HELP app_uptime_seconds Application uptime",
          "# TYPE app_uptime_seconds gauge",
          `app_uptime_seconds ${(Date.now() - startedAt) / 1000}`,
          "# HELP app_memory_usage_bytes Process RSS memory",
          "# TYPE app_memory_usage_bytes gauge",
          `app_memory_usage_bytes ${process.memoryUsage().rss}`,
          ""
        ].join("\n"));

      default:
        return respond(404, {
          error: "Route not found"
        });
    }
  });
}

if (require.main === module) {
  const server = createServer();
  const HOST = process.env.HOST || "127.0.0.1";

  server.listen(PORT, HOST, () => {
    console.log(JSON.stringify({
      level: "info",
      message: "Application started",
      port: PORT,
      host: HOST,
      version: VERSION,
      environment: ENVIRONMENT,
      hostname: os.hostname()
    }));
  });

  function shutdown(signal) {
    console.log(JSON.stringify({
      level: "info",
      message: "Graceful shutdown initiated",
      signal
    }));

    server.close(() => process.exit(0));

    setTimeout(() => process.exit(1), 10000).unref();
  }

  process.on("SIGTERM", () => shutdown("SIGTERM"));
  process.on("SIGINT", () => shutdown("SIGINT"));
}

module.exports = { createServer };
