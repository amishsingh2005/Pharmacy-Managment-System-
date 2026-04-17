const express   = require('express');
const router    = express.Router();
const drugCtrl  = require('../controllers/drugController');

// GET  /api/drugs           – list all drugs
router.get('/',           drugCtrl.getAllDrugs);

// GET  /api/drugs/search    – search by name/barcode
router.get('/search',     drugCtrl.searchDrugs);

// GET  /api/drugs/:barcode  – single drug
router.get('/:barcode',   drugCtrl.getDrugByBarcode);

// POST /api/drugs/addDrug   – add via stored procedure
router.post('/addDrug',   drugCtrl.addDrug);

// PUT  /api/drugs/updateDrug
router.put('/updateDrug', drugCtrl.updateDrug);

// DELETE /api/drugs/deleteDrug/:barcode
router.delete('/deleteDrug/:barcode', drugCtrl.deleteDrug);

module.exports = router;
