const express = require('express');
const {
    buatAkunPegawai,
    getSemuaAkunPegawai,
    hapusAkunPegawai,
    cariKepalaUpt,
    tambahFolderUpt,
    getSemuaUpt,
    getPegawaiByUpt,
    cariPetugas,
    tambahPetugasMassal,
    removePegawaiDariUpt
} = require('../controllers/superAdminController');
const router = express.Router();
router.post('/buat-akun', buatAkunPegawai);
router.get('/akun', getSemuaAkunPegawai);
router.delete('/akun/:id', hapusAkunPegawai);
router.get('/cari-kepala-upt/:id_pegawai', cariKepalaUpt);
router.post('/tambah-upt', tambahFolderUpt);
router.get('/upt', getSemuaUpt);
router.get('/upt/:uptId/pegawai', getPegawaiByUpt);
router.get('/cari-petugas/:id_pegawai', cariPetugas);
router.post('/tambah-petugas-massal', tambahPetugasMassal);
router.put('/remove-pegawai-upt/:id', removePegawaiDariUpt);

module.exports = router;