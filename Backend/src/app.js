const express = require("express");
const cookieParser = require("cookie-parser");
const cors = require("cors");

const app = express();

// Trust Nginx reverse proxy
app.set("trust proxy", 1);

// Middleware
app.use(cookieParser());
app.use(express.json());

// Allowed frontend origins
const allowedOrigins = [
    "http://localhost:5173",
    "https://interview-ai-one-sigma.vercel.app",
    process.env.CLIENT_URL
].filter(Boolean);

// CORS configuration
app.use(cors({
    origin: (origin, callback) => {
        if (!origin || allowedOrigins.includes(origin)) {
            return callback(null, true);
        }

        return callback(new Error("Not allowed by CORS"));
    },
    credentials: true,
}));

// Root endpoint
app.get("/", (req, res) => {
    res.send("API is running successfully 🚀");
});

// Backend health check
app.get("/health", (req, res) => {
    res.status(200).json({
        status: "ok",
        message: "Interview-AI backend is running",
        uptime: process.uptime(),
        timestamp: new Date().toISOString()
    });
});

// Import routes
const authRouter = require("./routes/auth.routes.js");
const interviewRouter = require("./routes/interview.routes.js");

// Register routes
app.use("/api/auth", authRouter);
app.use("/api/interview", interviewRouter);

// Export application
module.exports = app;