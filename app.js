const express = require("express");
const app = express();
const PORT = 3000;

app.get("/", (req, res) => {
  res.send("<h1>Hello from my Dockerized Node.js Application!</h1><p>Task 4.2 completed successfully.</p>");
});

app.get("/health", (req, res) => {
  res.json({ status: "healthy" });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log("Node.js application running on port " + PORT);
});
