const pool = require('../db');

// ── GET daily report using cursor-based stored procedure ─────
exports.getDailyReport = async (req, res) => {
    const date = req.query.date || new Date().toISOString().split('T')[0];
    try {
        await pool.execute('CALL generate_daily_sales_report(?, @p_report)', [date]);
        const [[{ 'p_report': report }]] = await pool.execute('SELECT @p_report AS p_report');
        res.json({ success: true, date, report });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
