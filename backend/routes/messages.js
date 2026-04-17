const express    = require('express');
const router     = express.Router();
const msgCtrl    = require('../controllers/messageController');

// POST /api/messages/sendMessage
router.post('/sendMessage', msgCtrl.sendMessage);

// GET  /api/messages            – messages for/from a user
router.get('/',             msgCtrl.getMessages);

// GET  /api/messages/users      – list all users (for compose dropdown)
router.get('/users',        msgCtrl.getUserList);

module.exports = router;
