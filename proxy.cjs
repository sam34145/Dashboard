// proxy.cjs
const express = require("express");
const fetch = require("node-fetch");
const app = express();

const REDMINE_URL = "https://support.credenceanalytics.com";
const API_KEY = "ae3ee5c37b8734b2d5af70b00a2a67ffb16af99e"; // your token
const PORT = 3002;

// CORS middleware
app.use((req, res, next) => {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET,OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, X-Redmine-API-Key");
  if (req.method === "OPTIONS") return res.sendStatus(200);
  next();
});

// Catch-all route
app.all("*", async (req, res) => {
  const target = `${REDMINE_URL}${req.originalUrl}`;
  console.log(`→ Forwarding: ${target}`);

  try {
    const response = await fetch(target, {
      headers: { "X-Redmine-API-Key": API_KEY },
    });

    const text = await response.text();
    res.status(response.status);
    res.setHeader("Access-Control-Allow-Origin", "*");
    res.setHeader("Content-Type", response.headers.get("content-type") || "application/json");
    res.send(text);
  } catch (err) {
    console.error("❌ Proxy error:", err);
    res.status(500).send(err.toString());
  }
});

app.listen(PORT, () => {
  console.log(`✅ Redmine proxy running on http://localhost:${PORT}`);
  console.log(`   Forwarding to ${REDMINE_URL}`);
});
