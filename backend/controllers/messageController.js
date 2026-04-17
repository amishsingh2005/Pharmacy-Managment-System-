const pool = require('../db');

// ── POST send message (via stored procedure) ─────────────────
exports.sendMessage = async (req, res) => {
    const { from_user_id, to_user_id, message_text } = req.body;
    if (!from_user_id || !to_user_id || !message_text) {
        return res.status(400).json({ success: false, message: 'from, to, and message are required.' });
    }
    try {
        await pool.execute(
            'CALL send_message(?, ?, ?, @p_result)',
            [from_user_id, to_user_id, message_text]
        );
        const [[{ 'p_result': msg }]] = await pool.execute('SELECT @p_result AS p_result');
        const success = msg && msg.startsWith('SUCCESS');
        res.status(success ? 200 : 400).json({ success, message: msg });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET messages (inbox/outbox for a user) ───────────────────
exports.getMessages = async (req, res) => {
    const { user_id } = req.query;
    try {
        const [rows] = await pool.execute(
            `SELECT m.*,
                    uf.name AS from_name,
                    ut.name AS to_name
             FROM MESSAGE_HISTORY m
             INNER JOIN USERS uf ON m.message_from = uf.id
             INNER JOIN USERS ut ON m.message_to   = ut.id
             WHERE m.message_from = ? OR m.message_to = ?
             ORDER BY m.date DESC, m.time DESC`,
            [user_id, user_id]
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET user list (for compose dropdown) ─────────────────────
exports.getUserList = async (req, res) => {
    try {
        const [rows] = await pool.execute('SELECT id, name, role FROM USERS ORDER BY name');
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
