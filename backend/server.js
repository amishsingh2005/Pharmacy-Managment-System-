const express = require('express');
const cors    = require('cors');
const dotenv  = require('dotenv');
const path    = require('path');

dotenv.config();

const app = express();

// ── Middleware ──────────────────────────────────────────────
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ── Static frontend (optional – open directly in browser too)
app.use('/frontend', express.static(path.join(__dirname, '..', 'frontend')));

// ── Routes ─────────────────────────────────────────────────
app.use('/api/auth',     require('./routes/auth'));
app.use('/api/drugs',    require('./routes/drugs'));
app.use('/api/purchase', require('./routes/purchase'));
app.use('/api/sales',    require('./routes/sales'));
app.use('/api/expiry',   require('./routes/expiry'));
app.use('/api/messages', require('./routes/messages'));
app.use('/api/users',    require('./routes/users'));
app.use('/api/report',   require('./routes/report'));

// ── Health Check ────────────────────────────────────────────
app.get('/api/health', (req, res) => {
    res.json({ status: 'Pharmacy API is running', time: new Date() });
});

// ── 404 ─────────────────────────────────────────────────────
app.use((req, res) => {
    res.status(404).json({ success: false, message: 'Route not found' });
});

// ── Error Handler ────────────────────────────────────────────
app.use((err, req, res, next) => {
    console.error('Server Error:', err);
    res.status(500).json({ success: false, message: 'Internal server error' });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log(`\n🏥  Pharmacy Management System API`);
    console.log(`✅  Server running on http://localhost:${PORT}`);
    console.log(`📋  Health check: http://localhost:${PORT}/api/health\n`);
});

module.exports = app;
