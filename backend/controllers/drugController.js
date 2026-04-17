const pool = require('../db');

// ── GET all drugs ─────────────────────────────────────────────
exports.getAllDrugs = async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `SELECT d.*, c.phone AS company_phone
             FROM DRUGS d
             LEFT JOIN COMPANY c ON d.company_name = c.name
             ORDER BY d.name`
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET drug by barcode ───────────────────────────────────────
exports.getDrugByBarcode = async (req, res) => {
    try {
        const [rows] = await pool.execute('SELECT * FROM DRUGS WHERE barcode = ?', [req.params.barcode]);
        if (!rows.length) return res.status(404).json({ success: false, message: 'Drug not found.' });
        res.json({ success: true, data: rows[0] });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── GET search drugs ──────────────────────────────────────────
exports.searchDrugs = async (req, res) => {
    const { q } = req.query;
    try {
        const [rows] = await pool.execute(
            'SELECT * FROM DRUGS WHERE name LIKE ? OR barcode LIKE ?',
            [`%${q}%`, `%${q}%`]
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── POST add drug (via stored procedure) ─────────────────────
exports.addDrug = async (req, res) => {
    const { barcode, name, type, dose, company_name, production_date,
            expiration_date, quantity, cost_price, selling_price, place } = req.body;

    if (!barcode || !name || !company_name || !production_date || !expiration_date) {
        return res.status(400).json({ success: false, message: 'Missing required drug fields.' });
    }

    try {
        const [result] = await pool.execute(
            `CALL add_drug(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, @p_result)`,
            [barcode, name, type, dose, company_name, production_date,
             expiration_date, quantity || 0, cost_price || 0, selling_price || 0, place || '']
        );
        const [[{ 'p_result': msg }]] = await pool.execute('SELECT @p_result AS p_result');
        const success = msg && msg.startsWith('SUCCESS');
        res.status(success ? 201 : 400).json({ success, message: msg });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── PUT update drug ───────────────────────────────────────────
exports.updateDrug = async (req, res) => {
    const { barcode, name, type, dose, company_name, production_date,
            expiration_date, quantity, cost_price, selling_price, place } = req.body;
    try {
        const [result] = await pool.execute(
            `UPDATE DRUGS SET name=?, type=?, dose=?, company_name=?, production_date=?,
             expiration_date=?, quantity=?, cost_price=?, selling_price=?, place=?
             WHERE barcode=?`,
            [name, type, dose, company_name, production_date,
             expiration_date, quantity, cost_price, selling_price, place, barcode]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Drug not found.' });
        }
        res.json({ success: true, message: 'Drug updated successfully.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ── DELETE drug ───────────────────────────────────────────────
exports.deleteDrug = async (req, res) => {
    try {
        const [result] = await pool.execute('DELETE FROM DRUGS WHERE barcode = ?', [req.params.barcode]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Drug not found.' });
        }
        res.json({ success: true, message: 'Drug deleted.' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
