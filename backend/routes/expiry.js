const express     = require('express');
const router      = express.Router();
const expiryCtrl  = require('../controllers/expiryController');

// GET /api/expiry     – expiring medicines (within 90 days)
router.get('/',         expiryCtrl.getExpiryMedicines);

// DELETE /api/expiry/:id – dismiss an expiry alert
router.delete('/:id',   expiryCtrl.deleteExpiryAlert);

module.exports = router;
