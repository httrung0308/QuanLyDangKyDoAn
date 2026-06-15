import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

admin.initializeApp();

const db = admin.firestore();
const auth = admin.auth();

/* createLecturerAccount: HTTP trigger để admin tạo tài khoản giảng viên.
   Dùng Firebase Admin SDK — createUser() phía server.
   HTTP trigger không qua App Check token như callable function. */

/* verifyAdminToken: lấy uid từ Authorization header (Bearer token).
   Trả về uid nếu token hợp lệ và user có role admin.
   Ném HttpsError nếu không hợp lệ. */
async function verifyAdminToken(
  authorizationHeader: string | null,
): Promise<string> {
  if (!authorizationHeader?.startsWith('Bearer ')) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Yêu cầu đăng nhập để thực hiện thao tác này.',
    );
  }

  const idToken = authorizationHeader.slice(7); // bỏ 'Bearer '

  let decodedToken: admin.auth.DecodedIdToken;
  try {
    decodedToken = await admin.auth().verifyIdToken(idToken);
  } catch {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Token không hợp lệ hoặc đã hết hạn.',
    );
  }

  const uid = decodedToken.uid;

  // Kiểm tra role admin trong Firestore
  const callerDoc = await db.collection('users').doc(uid).get();
  if (!callerDoc.exists || callerDoc.data()?.role !== 'admin') {
    throw new functions.https.HttpsError(
      'permission-denied',
      'Chỉ quản trị viên mới có quyền tạo tài khoản giảng viên.',
    );
  }

  return uid;
}

export const createLecturerAccount = functions.https.onRequest(
  async (req, res) => {
    // CORS cho Flutter mobile
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') {
      res.status(204).send('');
      return;
    }

    if (req.method !== 'POST') {
      res.status(405).json({error: 'Method not allowed'});
      return;
    }

    try {
      const adminUid = await verifyAdminToken(req.headers.authorization ?? null);

      const {email, name, phone, department} = req.body as {
        email?: string;
        name?: string;
        phone?: string;
        department?: string;
      };

      if (!email || !name) {
        res.status(400).json({
          error: 'invalid-argument',
          message: 'Email và họ tên là bắt buộc.',
        });
        return;
      }

      // Kiểm tra email chưa tồn tại
      try {
        await auth.getUserByEmail(email);
        // Không throw → email đã tồn tại
        res.status(409).json({
          error: 'already-exists',
          message: `Email ${email} đã được sử dụng.`,
        });
        return;
      } catch (err) {
        const code = (err as {code?: string}).code;
        if (code !== 'auth/user-not-found') {
          // Lỗi khác ngoài user-not-found → ném lại
          throw err;
        }
        // auth/user-not-found → OK, tiếp tục tạo user
      }

      // Tạo Firebase Auth user
      const userRecord = await auth.createUser({
        email,
        password: _generateTempPassword(),
        displayName: name,
      });

      // Tạo Firestore document cho giảng viên mới
      // mustChangePassword: true buộc giảng viên đổi mật khẩu ở lần đầu đăng nhập
      await db.collection('users').doc(userRecord.uid).set({
        id: userRecord.uid,
        email,
        displayName: name,
        phone: phone ?? '',
        department: department ?? '',
        role: 'lecturer',
        status: 'active',
        mustChangePassword: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      functions.logger.info(
        `Admin ${adminUid} created lecturer ${userRecord.uid} (${email})`,
      );

      res.status(200).json({uid: userRecord.uid, email, name});
    } catch (err: unknown) {
      functions.logger.error('createLecturerAccount error', err);
      if (err instanceof functions.https.HttpsError) {
        res.status(401).json({error: err.code, message: err.message});
      } else {
        res.status(500).json({error: 'internal', message: 'Có lỗi xảy ra.'});
      }
    }
  },
);

function _generateTempPassword(): string {
  return 'huit140@ltt';
}

/* verifyUserToken: lấy uid từ Authorization header (Bearer token) cho user thường.
   Trả về uid nếu token hợp lệ.
   Dùng cho các operation cần xác thực user đang đăng nhập (không cần role admin). */
async function verifyUserToken(
  authorizationHeader: string | null,
): Promise<string> {
  if (!authorizationHeader?.startsWith('Bearer ')) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Yêu cầu đăng nhập để thực hiện thao tác này.',
    );
  }

  const idToken = authorizationHeader.slice(7); // bỏ 'Bearer '

  let decodedToken: admin.auth.DecodedIdToken;
  try {
    decodedToken = await admin.auth().verifyIdToken(idToken);
  } catch {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Token không hợp lệ hoặc đã hết hạn.',
    );
  }

  return decodedToken.uid;
}

/* changePassword: HTTP trigger để đổi mật khẩu cho tài khoản hiện tại.
   Dùng Firebase Admin SDK nên KHÔNG yêu cầu recent authentication.
   Phù hợp khi lecturer bắt buộc đổi mật khẩu lần đầu. */
export const changePassword = functions.https.onRequest(
  async (req, res) => {
    // CORS cho Flutter mobile
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

    if (req.method === 'OPTIONS') {
      res.status(204).send('');
      return;
    }

    if (req.method !== 'POST') {
      res.status(405).json({error: 'Method not allowed'});
      return;
    }

    try {
      const uid = await verifyUserToken(req.headers.authorization ?? null);

      const {newPassword} = req.body as {
        newPassword?: string;
      };

      if (!newPassword || newPassword.length < 6) {
        res.status(400).json({
          error: 'invalid-argument',
          message: 'Mật khẩu phải có ít nhất 6 ký tự.',
        });
        return;
      }

      // Dùng Admin SDK đổi mật khẩu - không yêu cầu recent auth
      await auth.updateUser(uid, {password: newPassword});

      functions.logger.info(`User ${uid} changed their password`);

      res.status(200).json({success: true});
    } catch (err: unknown) {
      functions.logger.error('changePassword error', err);
      if (err instanceof functions.https.HttpsError) {
        res.status(401).json({error: err.code, message: err.message});
      } else {
        res.status(500).json({error: 'internal', message: 'Có lỗi xảy ra.'});
      }
    }
  },
);
