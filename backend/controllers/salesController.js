const pool = require('../db');

// ── POST sell medicine (via stored procedure) ────────────────
exports.sellMedicine = async (req, res) => {
    const { barcode, quantity, user_id } = req.body;
    if (!barcode || !quantity) {
        return res.status(400).json({ success: false, message: 'Barcode and quantity required.' });
    }
    try {
        await pool.execute(
            'CALL sell_medicine(?, ?, ?, @p_result)',
            [barcode, quantity, user_id || null]
        );
        const [[{ 'p_result': msg }]] = await pool.execute('SELECT @p_result AS p_result');
        const success = msg && msg.startsWith('SUCCESS');
        res.status(success ? 200 : 400).json({ success, message: msg });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET today's sales ────────────────────────────────────────
exports.getTodaySales = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `SELECT s.*, u.name AS sold_by
             FROM SALES s
             LEFT JOIN USERS u ON s.user_id = u.id
             WHERE s.date = CURRENT_DATE()
             ORDER BY s.sale_id DESC`
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET full sales history via view ──────────────────────────
exports.getSalesHistory = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `SELECT * FROM HISTORY_SALES ORDER BY date DESC, time DESC LIMIT 500`
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── DELETE a sale record ──────────────────────────────────────
exports.deleteSale = async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await pool.execute('DELETE FROM SALES WHERE sale_id = ?', [id]);
        if (result.affectedRows === 0)
            return res.status(404).json({ success: false, message: 'Sale not found.' });
        res.json({ success: true, message: 'Sale record deleted.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
