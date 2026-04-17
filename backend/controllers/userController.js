const pool = require('../db');

exports.getAllUsers = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            'SELECT id, name, phone, role, salary, dob, gender, address, created_at FROM USERS ORDER BY name'
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.getUserById = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            'SELECT id, name, phone, role, salary, dob, gender, address FROM USERS WHERE id = ?',
            [req.params.id]
        );
        if (!rows.length) return res.status(404).json({ success: false, message: 'User not found.' });
        res.json({ success: true, data: rows[0] });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.updateUser = async (req, res) => {
    const { name, phone, salary, dob, gender, address, role } = req.body;
    try {
        const [result] = await pool.execute(
            'UPDATE USERS SET name=?, phone=?, salary=?, dob=?, gender=?, address=?, role=? WHERE id=?',
            [name, phone, salary, dob, gender, address, role, req.params.id]
        );
        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'User not found.' });
        res.json({ success: true, message: 'User updated.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.deleteUser = async (req, res) => {
    try {
        const [result] = await pool.execute('DELETE FROM USERS WHERE id = ?', [req.params.id]);
        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: 'User not found.' });
        res.json({ success: true, message: 'User deleted.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
