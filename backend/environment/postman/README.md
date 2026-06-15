# Phase 2 API Testing — Postman

Collection + environment để test nhanh các endpoint đã build ở **Phase 02: Auth, Security & User Module**.

## Files

| File | Purpose |
|---|---|
| `doan-phase2.postman_collection.json` | Collection chứa tất cả request (Firebase Auth + User module + error cases + health) |
| `doan-phase2.postman_environment.json` | Environment chứa `base_url`, `firebase_api_key`, tài khoản test và các biến tự lưu (`idToken`, `uid`, ...) |

---

## 1. Chuẩn bị backend

```bash
# Terminal 1 — Postgres
cd environment   # (nơi chứa docker-compose.yml — nếu chưa có, tham khảo phase-01 doc)
docker compose up -d

# Terminal 2 — Spring Boot
cd backend
./mvnw spring-boot:run
# App lắng nghe ở http://localhost:8080
```

Kiểm tra nhanh:
- Health: http://localhost:8080/actuator/health
- Swagger UI: http://localhost:8080/swagger-ui.html

Firebase service account JSON (file `firebase-service-account.json`) phải có sẵn ở `backend/` — xem `phase-01-foundation-infrastructure.md`.

---

## 2. Import vào Postman

1. Mở Postman → **Import** → chọn cả 2 file trong folder này.
2. Ở góc phải trên cùng, chọn environment **"Doan Phase 2 (local)"**.
3. Xác nhận các biến sau đã có giá trị:
   - `base_url` = `http://localhost:8080`
   - `firebase_api_key` = đã điền sẵn Web API Key của project `flutter-courseregis` (Android). Nếu đổi project / đổi app, lấy lại từ `lib/firebase_options.dart` hoặc Firebase Console → Project settings → General → Your apps → Web API key.
   - `email` / `password` / `mssv` — tuỳ chỉnh tài khoản test.

---

## 3. Flow test chính (happy path)

Chạy theo đúng thứ tự dưới đây lần đầu tiên:

### Bước 1 — Tạo user Firebase
Folder **`0. Firebase Auth`** → **`Sign Up (new student)`**

- Nếu 200 → test script tự lưu `idToken`, `refreshToken`, `uid`, `email` vào environment.
- Nếu email đã tồn tại (400 `EMAIL_EXISTS`) → chạy **`Sign In (existing student)`** thay thế.

### Bước 2 — Self-register hồ sơ SV
Folder **`1. User - Self`** → **`Register student profile`**

- Endpoint `POST /api/v1/users/register` nhận `idToken` ngay trong body (không cần Authorization header — controller tự verify).
- Kỳ vọng: 200, `data.role = "STUDENT"`, row `users` được insert trong Postgres, Firebase custom claim `role=student` được set.

### Bước 3 — Refresh token để có claim `role=student`
Folder **`0. Firebase Auth`** → **`Sign In (existing student)`** (hoặc **`Refresh ID Token`**)

> **Rất quan trọng.** idToken Postman đang giữ được cấp *trước khi* backend set claim. Các request sau (`GET /users/me`, `PATCH /users/me`, ...) cần claim `role=student` để `FirebaseAuthFilter` gắn authority `ROLE_STUDENT` — nếu không refresh, filter vẫn cho đi qua (claim thiếu → default STUDENT) nhưng với endpoint admin/lecturer sẽ bị 403.

### Bước 4 — Gọi các endpoint tự thân
Folder **`1. User - Self`**:
- `Get me` → 200, trả full profile (email, mssv, role, faculty, ...).
- `Update me (partial)` → 200, đổi displayName / phone / className. Server không cho đổi `role`, `mssv`.
- `Register/rotate FCM token` → 200 (`data = null`).

### Bước 5 — Nhấn negative cases
Folder **`3. Negative / Error cases`**:
- `No bearer → 401 UNAUTHORIZED`
- `Student calls list → 403 ACCESS_DENIED` (chạy sau khi token đã có claim `role=student`)
- `Register with invalid MSSV → 400` (VALIDATION_ERROR)

---

## 4. Flow admin / lecturer

Phase 02 **không** có endpoint self-register cho ADMIN/LECTURER. Làm thủ công 1 lần:

1. Firebase Console → Authentication → Add user (email + password admin).
2. Lấy `uid` vừa tạo.
3. Set custom claim `role=admin` (chọn 1):
   - Dùng script `scripts/seed-admin.sh` nếu đã có.
   - Hoặc chạy 1 lần qua Firebase Admin SDK:
     ```bash
     # nodejs snippet
     admin.auth().setCustomUserClaims('<ADMIN_UID>', { role: 'admin' })
     ```
4. Insert row vào Postgres:
   ```sql
   INSERT INTO users (id, email, display_name, role, is_active)
   VALUES ('<ADMIN_UID>', '<email>', 'Admin', 'ADMIN', TRUE);
   ```
5. Trong Postman, đổi env `email`/`password` sang tài khoản admin → `Sign In` → idToken mới có claim `role=admin`.
6. Chạy folder **`2. User - Admin / Lecturer`**:
   - `List users (paged)` — params `page`, `size`, `role` (STUDENT/LECTURER/ADMIN).
   - `Get user by id` — dùng `{{userId}}` (tự lưu từ bước Register, hoặc paste thủ công).

Tương tự cho `role=lecturer` (Phase 06 sẽ có endpoint admin tạo lecturer; hiện tại cũng seed thủ công).

---

## 5. Cheatsheet endpoints Phase 02

| Method | Path | Auth | Mô tả |
|---|---|---|---|
| POST | `/api/v1/users/register` | idToken trong body | Self-register hồ sơ SV (role hardcode STUDENT) |
| GET  | `/api/v1/users/me` | Bearer | Lấy profile bản thân |
| PATCH | `/api/v1/users/me` | Bearer | Cập nhật partial (không đổi role/mssv) |
| POST | `/api/v1/users/me/fcm-token` | Bearer | Rotate FCM token |
| GET  | `/api/v1/users` | Bearer (ADMIN/LECTURER) | List phân trang + filter role |
| GET  | `/api/v1/users/{id}` | Bearer (ADMIN/LECTURER) | Chi tiết user |

Response envelope (thành công):
```json
{ "status": "success", "code": "OK", "message": "...", "data": { ... } }
```

Response envelope (lỗi):
```json
{ "status": "error", "code": "ACCESS_DENIED", "message": "..." }
```

---

## 6. Mẹo debug

- **401 trên mọi request** → `idToken` rỗng / hết hạn (1h). Chạy `Sign In` hoặc `Refresh ID Token`.
- **403 khi gọi `GET /api/v1/users`** → token của bạn không có claim `role=admin`/`role=lecturer`. Sau khi seed claim, *phải* Sign In lại.
- **409 ROLE_CONFLICT khi register** → uid đã tồn tại với role ≠ STUDENT (vd: seed admin). Dùng user khác.
- **400 VALIDATION_ERROR** — xem field `data.fields` trong response để biết field nào sai (MSSV chỉ nhận đúng 10 digit, phone 10-11 digit, dob phải ở quá khứ, v.v.).
- **Log Spring Boot**: DEBUG đã bật cho `com.doan.backend` ở `application-local.yml` → thấy ngay verify token, filter principal, service flow.
- **Query Postgres** (debugger):
  ```bash
  psql -h localhost -p $POSTGRES_PORT -U $POSTGRES_USER -d $POSTGRES_DB \
       -c "SELECT id, email, role, mssv, display_name FROM users ORDER BY created_at DESC;"
  ```

---

## 7. Unresolved questions

- Postman collection đang hardcode Android Web API Key. Nếu dự án chuyển qua restrict API key theo package name/SHA-1, script signUp/signIn sẽ fail — lúc đó phải tạo Firebase test project riêng hoặc dùng Emulator Suite.
- Chưa có helper CLI để seed admin 1 câu lệnh. Nên bổ sung ở Phase 06 (`CommandLineRunner --seed-admin-uid=<uid>`).
- Chưa có Newman/CI runner — nếu muốn chạy regression tự động sau này, viết thêm script `newman run` + cố định tài khoản test trước/xoá sau (`Delete Test User`).
