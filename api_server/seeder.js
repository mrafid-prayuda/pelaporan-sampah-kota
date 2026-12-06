const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const User = require('./models/User');

mongoose.connect('mongodb://localhost:27017/laporbersih_database')
  .then(() => console.log('✅ Terhubung ke MongoDB lokal...'))
  .catch(err => console.error('❌ Gagal konek ke MongoDB:', err));

const seedSuperAdmin = async () => {
  try {
    const existingAdmin = await User.findOne({ email: 'superadminmaster@gmail.co.id' });
    if (existingAdmin) {
      console.log('⚠️ Akun Super Admin sudah ada di database!');
      process.exit();
    }//
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash('superadmin01', salt);
    const superAdmin = new User({
      id_pegawai: '010101090901',
      nama_lengkap: 'Super Admin App',
      email: 'superadminapp@dlh.bdl.id',
      password: hashedPassword,
      no_handphone: 'Belum Ditambahkan',
      jenis_kelamin: 'Belum Diatur',
      role: 'super_admin',
      jabatan: 'Master Key Developer'
    });
    await superAdmin.save();
    console.log('🎉 Akun Super Admin berhasil dibuat dengan sukses!');
    process.exit();
  } catch (error) {
    console.error('❌ Terjadi kesalahan saat seeding:', error);
    process.exit(1);
  }
};

seedSuperAdmin();