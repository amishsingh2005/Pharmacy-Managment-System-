const pool = require('../db');

// ── POST purchase drug (via stored procedure) ────────────────
exports.purchaseDrug = async (req, res) => {
    const { barcode, drug_name, quantity, cost_price, company_name, user_id } = req.body;
    if (!barcode || !quantity || !company_name) {
        return res.status(400).json({ success: false, message: 'Barcode, quantity, and company required.' });
    }
    try {
        await pool.execute(
            'CALL purchase_drug(?, ?, ?, ?, ?, ?, @p_result)',
            [barcode, drug_name || '', quantity, cost_price || 0, company_name, user_id || null]
        );
        const [[{ 'p_result': msg }]] = await pool.execute('SELECT @p_result AS p_result');
        const success = msg && msg.startsWith('SUCCESS');
        res.status(success ? 200 : 400).json({ success, message: msg });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET all purchases ─────────────────────────────────────────
exports.getAllPurchases = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `SELECT p.*, c.phone AS company_phone, u.name AS purchased_by
             FROM PURCHASE p
             LEFT JOIN COMPANY c ON p.company_name = c.name
             LEFT JOIN USERS   u ON p.user_id = u.id
             ORDER BY p.purchase_date DESC`
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── DELETE a purchase record ──────────────────────────────────
exports.deletePurchase = async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await pool.execute('DELETE FROM PURCHASE WHERE purchase_id = ?', [id]);
        if (result.affectedRows === 0)
            return res.status(404).json({ success: false, message: 'Purchase not found.' });
        res.json({ success: true, message: 'Purchase record deleted.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
