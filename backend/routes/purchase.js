const express       = require('express');
const router        = express.Router();
const purchaseCtrl  = require('../controllers/purchaseController');

// POST /api/purchase      – record a purchase  (calls stored procedure)
router.post('/',    purchaseCtrl.purchaseDrug);

// GET  /api/purchase      – list all purchases
router.get('/',     purchaseCtrl.getAllPurchases);

// DELETE /api/purchase/:id – delete a purchase record
router.delete('/:id', purchaseCtrl.deletePurchase);

module.exports = router;
