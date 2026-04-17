const express      = require('express');
const router       = express.Router();
const salesCtrl    = require('../controllers/salesController');

// POST /api/sales        – sell medicine (calls stored procedure)
router.post('/',          salesCtrl.sellMedicine);

// GET  /api/sales        – today's sales
router.get('/',           salesCtrl.getTodaySales);

// GET  /api/sales/history – full history
router.get('/history',    salesCtrl.getSalesHistory);

// DELETE /api/sales/:id   – delete a sale record
router.delete('/:id',     salesCtrl.deleteSale);

module.exports = router;
