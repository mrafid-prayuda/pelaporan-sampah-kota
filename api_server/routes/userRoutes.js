const express = require('express');
const multer = require('multer');
const path = require('path');
const { editProfile } = require('../controllers/userController');

const router = express.Router();

const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'public/uploads/');
    },
    filename: function (req, file, cb) {
        cb(null, 'PROFILE_' + Date.now() + path.extname(file.originalname));
    }
});
const upload = multer({ storage: storage });
router.put('/edit-profile/:id', upload.single('foto_profile'), editProfile);

module.exports = router;