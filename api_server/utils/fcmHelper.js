const { getMessaging } = require('firebase-admin/messaging');

const sendNotification = async (fcmToken, title, body) => {
    if (!fcmToken) {
        console.log("FCM Token tidak ditemukan, notifikasi dibatalkan.");
        return;
    }
    const message = {
        notification: { title, body },
        token: fcmToken,
    };
    try {
        const response = await getMessaging().send(message);
        console.log('✅ Notifikasi terkirim:', response);
    } catch (error) {
        console.error('❌ Gagal mengirim notifikasi:', error.message);
    }
};

module.exports = { sendNotification };