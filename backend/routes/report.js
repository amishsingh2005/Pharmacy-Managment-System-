const express      = require('express');
const router       = express.Router();
const reportCtrl   = require('../controllers/reportController');

// GET /api/report/daily?date=YYYY-MM-DD
router.get('/daily', reportCtrl.getDailyReport);

module.exports = router;
