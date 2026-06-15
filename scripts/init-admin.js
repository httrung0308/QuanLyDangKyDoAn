/**
 * init-admin.js — Script khởi tạo tài khoản admin mặc định.
 * Chạy một lần duy nhất khi setup project lần đầu.
 *
 * Yêu cầu:
 *   1. Đặt biến môi trường GOOGLE_APPLICATION_CREDENTIALS trỏ đến file
 *      service account key (tải từ Firebase Console → Project Settings →
 *      Service Accounts → Generate New Private Key).
 *      Ví dụ: export GOOGLE_APPLICATION_CREDENTIALS="./service-account-key.json"
 *
 *   2. Cài dependencies: cd scripts && npm install
 *
 *   3. Chạy: node init-admin.js
 */

const {initializeApp, cert, getApps} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore, FieldValue} = require('firebase-admin/firestore');

// ── Cấu hình ──────────────────────────────────────────────────────────────
const PROJECT_ID = 'flutter-courseregis';
const ADMIN_EMAIL = 'admin@huit.edu.vn';
const ADMIN_PASSWORD = 'admin123';
const ADMIN_NAME = 'Quản trị viên';
// ──────────────────────────────────────────────────────────────────────────

// Khởi tạo Firebase Admin SDK
if (!getApps().length) {
  initializeApp({
    credential: cert(
      process.env.GOOGLE_APPLICATION_CREDENTIALS
        ? require(require('path').resolve(process.env.GOOGLE_APPLICATION_CREDENTIALS))
        : (() => { throw new Error('GOOGLE_APPLICATION_CREDENTIALS chưa được đặt.\nXem hướng dẫn ở đầu file.'); })()
    ),
    projectId: PROJECT_ID,
  });
}

const auth = getAuth();
const db = getFirestore();

async function initAdmin() {
  console.log(`\n🔧 Khởi tạo tài khoản admin cho project: ${PROJECT_ID}`);
  console.log(`   Email: ${ADMIN_EMAIL}`);
  console.log(`   Mật khẩu: ${ADMIN_PASSWORD}\n`);

  let uid;

  // Kiểm tra tài khoản admin đã tồn tại chưa
  try {
    const existing = await auth.getUserByEmail(ADMIN_EMAIL);
    uid = existing.uid;
    console.log(`ℹ️  Tài khoản đã tồn tại (uid: ${uid}), cập nhật Firestore nếu cần...`);
  } catch (err) {
    if (err.code !== 'auth/user-not-found') throw err;

    // Tạo mới Firebase Auth user
    const userRecord = await auth.createUser({
      email: ADMIN_EMAIL,
      password: ADMIN_PASSWORD,
      displayName: ADMIN_NAME,
      emailVerified: true,
    });
    uid = userRecord.uid;
    console.log(`✅ Firebase Auth user tạo thành công (uid: ${uid})`);
  }

  // Tạo hoặc cập nhật Firestore document
  const userRef = db.collection('users').doc(uid);
  const doc = await userRef.get();

  if (!doc.exists) {
    await userRef.set({
      id: uid,
      email: ADMIN_EMAIL,
      name: ADMIN_NAME,
      phone: '',
      role: 'admin',
      status: 'active',
      createdAt: FieldValue.serverTimestamp(),
    });
    console.log('✅ Firestore document tạo thành công');
  } else if (doc.data().role !== 'admin') {
    await userRef.update({role: 'admin'});
    console.log('✅ Cập nhật role thành admin');
  } else {
    console.log('ℹ️  Firestore document đã tồn tại và đúng role');
  }

  console.log('\n🎉 Hoàn thành! Đăng nhập bằng:');
  console.log(`   Email   : ${ADMIN_EMAIL}`);
  console.log(`   Mật khẩu: ${ADMIN_PASSWORD}\n`);
}

initAdmin().catch((err) => {
  console.error('\n❌ Lỗi:', err.message);
  process.exit(1);
});
