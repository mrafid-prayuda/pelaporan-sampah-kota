const express = require('express');
const multer = require('multer');
const path = require('path');
const {
    buatLaporan,
    getLaporanByUser,
    hapusLaporan,
    getSemuaLaporan,
    updateStatusLaporan,
    forwardLaporanKeUPT,
    getLaporanByUpt,
    getLaporanByPetugas,
    tugaskanPetugas,
    getLaporanById,
    tambahPetugasLaporan,
    selesaiTugas
} = require('../controllers/laporanController');

const router = express.Router();
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'public/uploads/');
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});

const upload = multer({ storage: storage });
router.post('/buat', upload.fields([
    { name: 'foto', maxCount: 8 },
    { name: 'video', maxCount: 2 }
]), buatLaporan);

router.get('/user/:user_id', getLaporanByUser);
router.delete('/hapus/:id', hapusLaporan);
router.get('/', getSemuaLaporan);
router.get('/detail/:id', getLaporanById);
router.put('/:id/status', updateStatusLaporan);
router.put('/:id/forward', forwardLaporanKeUPT);
router.get('/upt/:upt_id', getLaporanByUpt);
router.get('/petugas/:id', getLaporanByPetugas);
router.put('/:id/tugaskan', tugaskanPetugas);
router.put('/:id/tambah-petugas', tambahPetugasLaporan);

router.put('/:id/selesai-tugas', upload.fields([
    { name: 'foto_bukti', maxCount: 1 },
    { name: 'video_bukti', maxCount: 1 }
]), selesaiTugas);

module.exports = router;