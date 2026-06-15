# Quan Ly Dang Ky Do An

Quan Ly Dang Ky Do An la he thong ho tro quan ly dang ky nhom va do an theo hoc phan. Du an gom ung dung Flutter cho sinh vien/giang vien/admin, backend REST API bang Spring Boot, cong thong tin CMS cho nhan su/giang vien, Firebase Functions va bo cau hinh Firebase.

Ung dung tap trung vao cac nghiep vu chinh cua quy trinh lam do an: dang ky tai khoan, quan ly hoc phan, tao nhom, moi/tham gia nhom, de xuat hoac chon de tai, duyet dang ky, giao viec trong nhom, quan ly tai lieu, danh gia cheo, thong bao va theo doi tien do.

## Vai tro nguoi dung

- `student`: dang ky tai khoan, xem hoc phan, tao/tham gia nhom, dang ky de tai, quan ly cong viec/tai lieu nhom, danh gia thanh vien.
- `lecturer`: quan ly hoc phan duoc phu trach, quan ly de tai, duyet de tai/dang ky, theo doi nhom va xuat du lieu phuc vu giang day.
- `admin`: quan tri he thong, tao tai khoan giang vien, quan ly hoc phan, import danh sach sinh vien, khoa/mo tai khoan, xem dashboard tong quan.

## Thanh phan he thong

| Thu muc | Vai tro |
| --- | --- |
| `lib/` | Ung dung Flutter chinh, chay tren mobile va cac nen tang Flutter ho tro. |
| `backend/` | Spring Boot REST API, xu ly nghiep vu, xac thuc Firebase ID token, PostgreSQL, Flyway migration. |
| `cms/` | Staff CMS bang React + Vite + TypeScript cho admin va lecturer. |
| `functions/` | Firebase Cloud Functions TypeScript, gom API tao tai khoan lecturer va doi mat khau qua Firebase Admin SDK. |
| `scripts/` | Script khoi tao tai khoan admin Firebase/Firestore lan dau. |
| `backend/environment/` | Docker Compose cho PostgreSQL va pgAdmin, env mau, Postman collections. |
| `backend/src/main/resources/db/migration/` | Flyway migrations tao schema va cac thay doi database. |
| `doan-data.sql` | File SQL du lieu/backup duoc dua kem repo theo yeu cau. |
| `firestore.rules`, `storage.rules`, `firestore.indexes.json` | Cau hinh Firebase Firestore/Storage. |

## Cong nghe su dung

- Flutter / Dart SDK `^3.10.7`
- Provider, Dio, Firebase Auth/Core/Firestore/Storage/Messaging/App Check
- SQLite local cache (`sqflite`) va co che dong bo khi co mang
- Spring Boot `4.0.5`, Java `21`, Maven Wrapper
- Spring Security, Spring Data JPA, Validation, Actuator
- PostgreSQL, Flyway, Testcontainers
- Firebase Admin SDK, Firebase Cloud Functions Node.js `20`
- React `19`, Vite `6`, TypeScript, Ant Design, TanStack Query, ECharts
- Vitest, Playwright, Flutter test, JUnit/Testcontainers

## Chuc nang chinh

### Ung dung Flutter

- Dang nhap/dang ky bang Firebase Auth va dong bo ho so nguoi dung voi backend.
- Quy trinh dang ky nhieu buoc, co ho tro camera/OCR de doc thong tin the sinh vien.
- Dashboard rieng cho student, lecturer va admin.
- Xem danh sach hoc phan, chi tiet hoc phan, danh sach de tai va chi tiet de tai.
- Tao nhom, tham gia nhom bang ma moi/QR, xem nhom dang mo, roi nhom, chuyen truong nhom.
- Gui/duyet yeu cau tham gia nhom.
- Dang ky de tai, duyet/tu choi/huy dang ky.
- Quan ly cong viec nhom, cap nhat trang thai va uu tien.
- Quan ly tai lieu nhom va tep dinh kem de tai qua Firebase Storage.
- Ban be, loi moi ket ban va tim kiem nguoi dung.
- Danh gia cheo thanh vien trong nhom.
- Thong bao trong ung dung va FCM.
- Cache offline bang SQLite cho mot so du lieu nghiep vu.

### Backend Spring Boot

- REST API theo tien to `/api/v1`.
- Xac thuc stateless bang Firebase ID token trong header `Authorization: Bearer <token>`.
- Phan quyen bang role luu trong database: `STUDENT`, `LECTURER`, `ADMIN`.
- Endpoint cong khai: `/api/v1/users/register`, Swagger UI va Actuator health/info.
- Quan ly user, course, topic, group, registration, join request, task, peer review, friendship, notification.
- Module admin tao lecturer, import danh sach sinh vien, thong ke dashboard, enable/disable user.
- Module staff dashboard, theo doi workflow hoc phan, audit nhom, danh sach sinh vien chua co nhom va export du lieu.
- Migration database bang Flyway tu `backend/src/main/resources/db/migration`.
- Swagger UI mac dinh tai `http://localhost:8080/swagger-ui.html`.

### Staff CMS

- Giao dien web cho admin va lecturer.
- Dang nhap qua Firebase Auth, route guard theo role va yeu cau doi mat khau lan dau.
- Admin dashboard, quan ly hoc phan, import danh sach sinh vien, tao lecturer, quan ly user.
- Lecturer dashboard, workspace quan ly hoc phan, de tai va nhom.
- Quan ly de tai: tao/sua/xoa, import Excel, review de tai sinh vien tu de xuat, quan ly attachment.
- Group oversight: audit nhom theo hoc phan, xem chi tiet nhom, sinh vien chua co nhom, export topics/groups/roster.

### Firebase

- Firebase Auth dung cho dang nhap va ID token.
- Firebase Storage dung cho tai lieu nhom va tep dinh kem de tai.
- Firestore/Storage rules nam trong repo.
- Firebase Functions:
  - `createLecturerAccount`: admin tao tai khoan lecturer.
  - `changePassword`: doi mat khau nguoi dung bang Admin SDK.

## Yeu cau cai dat

- Git
- Flutter SDK phu hop Dart `^3.10.7`
- JDK `21`
- Docker va Docker Compose
- Node.js `20` va npm
- Firebase CLI neu can deploy Functions/Rules
- Mot Firebase project va service account key cho backend/scripts

## Cau hinh bao mat

Repo khong commit cac file secret. Can tu tao/cap nhat cac file sau tren may local:

- `backend/firebase-service-account.json`
- `scripts/service-account-key.json` hoac bien moi truong `GOOGLE_APPLICATION_CREDENTIALS`
- `backend/environment/.env`
- `cms/.env.local`

Khong dua len GitHub cac file `.env`, service account key, private key, database data folder, build output hoac `node_modules`.

## Chay database local

```bash
cd backend/environment
cp .env.example .env
docker compose up -d
```

Neu muon bat pgAdmin:

```bash
docker compose --profile tools up -d
```

Database schema duoc backend quan ly bang Flyway. File `doan-data.sql` la SQL snapshot/du lieu kem theo repo; neu can import thu cong, hay dam bao database dang dung dung host/port/user/password trong `.env` truoc khi chay lenh `psql`.

## Chay backend

Dat service account Firebase cho backend:

```bash
copy path\to\firebase-service-account.json backend\firebase-service-account.json
```

Chay backend:

```bash
cd backend
.\mvnw.cmd spring-boot:run
```

Tren Linux/macOS:

```bash
cd backend
./mvnw spring-boot:run
```

Mac dinh backend chay tai:

- API: `http://localhost:8080/api/v1`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- Health: `http://localhost:8080/actuator/health`

Cac bien moi truong backend thuong dung:

- `POSTGRES_DB`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_PORT`

## Chay ung dung Flutter

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Neu chay tren Android emulator, thuong dung:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

Neu chay tren thiet bi that, dung IP may tinh trong cung mang:

```bash
flutter run --dart-define=API_BASE_URL=http://<LAN_IP>:8080
```

Co the truyen nhieu base URL de app tu thu:

```bash
flutter run --dart-define=API_BASE_URLS=http://127.0.0.1:8080,http://<LAN_IP>:8080
```

## Chay Staff CMS

Tao file cau hinh:

```bash
cd cms
copy .env.example .env.local
```

Cap nhat `.env.local`:

```env
VITE_API_BASE_URL=http://localhost:8080/api/v1
VITE_FIREBASE_API_KEY=...
VITE_FIREBASE_AUTH_DOMAIN=...
VITE_FIREBASE_PROJECT_ID=...
VITE_FIREBASE_APP_ID=...
```

Chay CMS:

```bash
npm install
npm run dev
```

Build production:

```bash
npm run build
```

## Firebase Functions

```bash
cd functions
npm install
npm run build
```

Deploy khi da dang nhap Firebase CLI va chon dung project:

```bash
firebase deploy --only functions
```

Deploy Firestore/Storage rules neu can:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## Khoi tao admin lan dau

Script trong `scripts/init-admin.js` dung Firebase Admin SDK de tao/cap nhat tai khoan admin va Firestore document tuong ung.

```bash
cd scripts
npm install
set GOOGLE_APPLICATION_CREDENTIALS=.\service-account-key.json
npm run init-admin
```

Tren Linux/macOS:

```bash
cd scripts
npm install
export GOOGLE_APPLICATION_CREDENTIALS=./service-account-key.json
npm run init-admin
```

Nen doi mat khau mac dinh va thong tin admin sau khi khoi tao.

## Kiem thu

Backend:

```bash
cd backend
.\mvnw.cmd test
.\mvnw.cmd verify
```

Flutter:

```bash
flutter test
```

CMS:

```bash
cd cms
npm run test
npm run build
npm run test:e2e
```

Functions:

```bash
cd functions
npm run build
```

## Cau truc API noi bat

- `POST /api/v1/users/register`
- `GET/PATCH /api/v1/users/me`
- `GET/POST/PATCH/DELETE /api/v1/courses`
- `GET/POST/PATCH/DELETE /api/v1/courses/{courseId}/topics`
- `GET/POST/PATCH/DELETE /api/v1/groups`
- `POST /api/v1/groups/{id}/join-requests`
- `POST /api/v1/registrations`
- `PATCH /api/v1/registrations/{id}/approve`
- `PATCH /api/v1/registrations/{id}/reject`
- `POST /api/v1/groups/{id}/tasks`
- `POST /api/v1/peer-reviews`
- `GET /api/v1/notifications/me`
- `GET /api/v1/admin/dashboard/stats`
- `GET /api/v1/staff/dashboard/summary`
- `GET /api/v1/staff/courses/{courseId}/exports/topics`
- `GET /api/v1/staff/courses/{courseId}/exports/groups`
- `GET /api/v1/staff/courses/{courseId}/exports/roster`

Xem day du va thu API bang Swagger UI sau khi backend chay: `http://localhost:8080/swagger-ui.html`.

## Ghi chu du lieu

- Schema chinh nam trong Flyway migrations `V1` den `V18`.
- `backend/environment/doan.backup` va `doan-data.sql` la du lieu/backup kem theo project.
- Neu import snapshot vao database da co migration, can can than voi duplicate schema/data.
- Thu muc `backend/environment/postgres/data/` la volume local va khong duoc commit.

## Git hygiene

`.gitignore` goc da loai tru cac thanh phan sinh tu dong va file nhay cam:

- `.env`, `.env.local`, `.env.*` tru `.env.example`
- service account/private key
- `node_modules/`
- Flutter/Android/iOS build output
- Maven target
- Postgres data volume
- test report/cache
