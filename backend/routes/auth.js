const express  = require('express');
const router   = express.Router();
const authCtrl = require('../controllers/authController');

// POST /api/auth/register
router.post('/register', authCtrl.register);

// POST /api/auth/login
router.post('/login', authCtrl.login);

// POST /api/auth/logout
router.post('/logout', authCtrl.logout);

module.exports = router;
