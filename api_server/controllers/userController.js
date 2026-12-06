const User = require('../models/User');
const Masyarakat = require('../models/Masyarakat');

const editProfile = async (req, res) => {
    try {
        const userId = req.params.id;
        const { nama_lengkap, email, no_handphone, jenis_kelamin } = req.body;
        let account = await Masyarakat.findById(userId);
        if (!account) {
            account = await User.findById(userId);
        }
        if (!account) {
            return res.status(404).json({ message: 'User tidak ditemukan!' });
        }
        if (email && email !== account.email) {
            const existingInMasyarakat = await Masyarakat.findOne({ email });
            const existingInUser = await User.findOne({ email });

            if (existingInMasyarakat || existingInUser) {
                return res.status(400).json({ message: 'Email sudah terdaftar, gunakan email lain!' });
            }
        }
        account.nama_lengkap = nama_lengkap || account.nama_lengkap;
        account.email = email || account.email;
        account.no_handphone = no_handphone || account.no_handphone;
        account.jenis_kelamin = jenis_kelamin || account.jenis_kelamin;
        if (req.file) {
            account.foto_profile = req.file.filename;
        }
        await account.save();
        res.status(200).json({
            message: 'Profile berhasil diperbarui!',
            user: account
        });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan server saat edit profile', error: error.message });
    }
};

const updateFcmToken = async (req, res) => {
    try {
        const { userId, fcmToken } = req.body;
        let account = await User.findById(userId);
        if (!account) {
            account = await Masyarakat.findById(userId);
        }
        if (!account) {
            return res.status(404).json({ message: 'User tidak ditemukan' });
        }
        account.fcm_token = fcmToken;
        await account.save();
        res.status(200).json({ message: 'FCM Token berhasil diperbarui' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan saat update token', error: error.message });
    }
};

module.exports = { editProfile, updateFcmToken };