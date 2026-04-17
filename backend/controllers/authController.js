const pool   = require('../db');
const bcrypt = require('bcrypt');
const jwt    = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'pharmacy_secret';

// ── Register ─────────────────────────────────────────────────
exports.register = async (req, res) => {
    const { name, password, salary, phone, dob, gender, address, role } = req.body;
    if (!name || !password || !phone || !gender) {
        return res.status(400).json({ success: false, message: 'Missing required fields.' });
    }
    try {
        const hashed = await bcrypt.hash(password, 10);
        const [result] = await pool.execute(
            `INSERT INTO USERS (name, password, salary, phone, dob, gender, address, role)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [name, hashed, salary || 0, phone, dob || null, gender, address || '', role || 'pharmacist']
        );
        res.json({ success: true, message: 'User registered.', userId: result.insertId });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ success: false, message: 'Phone number already registered.' });
        }
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── Login ─────────────────────────────────────────────────────
exports.login = async (req, res) => {
    const { phone, password } = req.body;
    if (!phone || !password) {
        return res.status(400).json({ success: false, message: 'Phone and password required.' });
    }
    try {
        const [rows] = await pool.execute('SELECT * FROM USERS WHERE phone = ?', [phone]);
        if (!rows.length) {
            return res.status(401).json({ success: false, message: 'Invalid credentials.' });
        }
        const user = rows[0];
        const match = await bcrypt.compare(password, user.password);
        if (!match) {
            return res.status(401).json({ success: false, message: 'Invalid credentials.' });
        }

        // Record login session
        await pool.execute(
            'INSERT INTO LOGIN (user_id, date, time, type) VALUES (?, CURRENT_DATE(), CURRENT_TIME(), ?)',
            [user.id, 'login']
        );

        const token = jwt.sign(
            { id: user.id, name: user.name, role: user.role },
            JWT_SECRET,
            { expiresIn: '8h' }
        );

        res.json({
            success: true,
            message: 'Login successful.',
            token,
            user: { id: user.id, name: user.name, role: user.role, phone: user.phone }
        });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── Logout ────────────────────────────────────────────────────
exports.logout = async (req, res) => {
    const { userId } = req.body;
    try {
        if (userId) {
            await pool.execute(
                'INSERT INTO LOGIN (user_id, date, time, type) VALUES (?, CURRENT_DATE(), CURRENT_TIME(), ?)',
                [userId, 'logout']
            );
        }
        res.json({ success: true, message: 'Logged out.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
