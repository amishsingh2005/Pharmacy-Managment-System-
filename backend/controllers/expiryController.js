const pool = require('../db');

// ── GET expiring medicines ────────────────────────────────────
exports.getExpiryMedicines = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `SELECT e.*, d.company_name, d.selling_price,
                    DATEDIFF(e.date_of_expiry, CURRENT_DATE()) AS days_remaining
             FROM EXPIRY e
             INNER JOIN DRUGS d ON e.product_code = d.barcode
             ORDER BY e.date_of_expiry ASC`
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── DELETE an expiry alert record ───────────────────────────
exports.deleteExpiryAlert = async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await pool.execute('DELETE FROM EXPIRY WHERE expiry_id = ?', [id]);
        if (result.affectedRows === 0)
            return res.status(404).json({ success: false, message: 'Alert not found.' });
        res.json({ success: true, message: 'Expiry alert dismissed.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
