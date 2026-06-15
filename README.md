# Project Registration Management System

Project Registration Management System is a full-stack platform for managing course-based project registration workflows. It includes a Flutter client application, a Spring Boot REST API, a React staff CMS, Firebase Cloud Functions, Firebase security rules, and SQL/database assets.

The system is designed for academic project coordination: students form groups, join courses, propose or select topics, register their groups, manage tasks and documents, receive notifications, and submit peer reviews. Lecturers and administrators can supervise courses, topics, groups, registrations, student rosters, and workflow reports from both the mobile app and the staff CMS.

## User Roles

- `student`: registers an account, views enrolled courses, creates or joins groups, registers topics, manages group tasks/documents, and submits peer reviews.
- `lecturer`: manages assigned courses, topics, group registration approvals, topic proposals, attachments, group status, and teaching exports.
- `admin`: manages system-wide courses, lecturer accounts, student rosters, user activation status, dashboards, and staff-level oversight.

## Repository Structure

| Path | Purpose |
| --- | --- |
| `lib/` | Main Flutter application for students, lecturers, and admins. |
| `backend/` | Spring Boot REST API with Firebase authentication, PostgreSQL persistence, and Flyway migrations. |
| `cms/` | React + Vite + TypeScript staff CMS for admin and lecturer workflows. |
| `functions/` | Firebase Cloud Functions written in TypeScript. |
| `scripts/` | One-time Firebase Admin setup scripts. |
| `backend/environment/` | Local Docker infrastructure for PostgreSQL and pgAdmin, plus Postman collections. |
| `backend/src/main/resources/db/migration/` | Flyway database schema migrations. |
| `doan-data.sql` | SQL data/backup file included with the repository. |
| `firestore.rules`, `storage.rules`, `firestore.indexes.json` | Firebase Firestore and Storage configuration. |

## Technology Stack

- Flutter and Dart SDK `^3.10.7`
- Provider, Dio, Firebase Auth, Firestore, Storage, Messaging, and App Check
- Local SQLite caching with `sqflite`
- Spring Boot `4.0.5`, Java `21`, Maven Wrapper
- Spring Security, Spring Data JPA, Validation, Actuator
- PostgreSQL, Flyway, Testcontainers
- Firebase Admin SDK and Firebase Cloud Functions on Node.js `20`
- React `19`, Vite `6`, TypeScript, Ant Design, TanStack Query, ECharts
- Vitest, Playwright, Flutter test, JUnit, and Testcontainers

## Core Features

### Flutter Application

- Firebase Auth sign-in/sign-up with backend profile synchronization.
- Multi-step registration flow with camera/OCR support for student card parsing.
- Role-based dashboards for students, lecturers, and admins.
- Course list/detail, topic list/detail, and topic registration workflows.
- Group creation, invite-code/QR joining, open group discovery, leaving groups, and leader transfer.
- Join request submission and approval.
- Topic proposal, approval, rejection, and cancellation workflows.
- Group task management with status and priority updates.
- Group document metadata and topic attachment handling through Firebase Storage.
- Friend requests, user search, and friendship management.
- Peer review submission and review history.
- In-app notifications and Firebase Cloud Messaging support.
- Offline-oriented local caching for selected business data.

### Spring Boot Backend

- REST API under `/api/v1`.
- Stateless authentication with Firebase ID tokens via `Authorization: Bearer <token>`.
- Database-backed authorization using roles: `STUDENT`, `LECTURER`, and `ADMIN`.
- Public access for `/api/v1/users/register`, Swagger UI, and Actuator health/info.
- Modules for users, courses, topics, groups, registrations, join requests, tasks, peer reviews, friendships, notifications, admin, and staff workflows.
- Admin capabilities for lecturer creation, student roster import, dashboard statistics, and user activation control.
- Staff dashboard APIs for course workflow tracking, group auditing, ungrouped student discovery, and spreadsheet exports.
- PostgreSQL schema management through Flyway migrations.
- Swagger UI available at `http://localhost:8080/swagger-ui.html`.

### Staff CMS

- Web workspace for administrators and lecturers.
- Firebase Auth login with role guards and first-login password-change handling.
- Admin dashboard, course management, student roster import, lecturer creation, and user management.
- Lecturer dashboard and course workspace.
- Topic management: create, update, delete, import from Excel, review student proposals, and manage attachments.
- Group oversight: audit groups by course, inspect group details, view ungrouped students, and export topics/groups/rosters.

### Firebase

- Firebase Auth is used for user authentication and ID tokens.
- Firebase Storage is used for group documents and topic attachments.
- Firestore and Storage rules are versioned in the repository.
- Firebase Functions include:
  - `createLecturerAccount`: creates lecturer accounts through Firebase Admin SDK.
  - `changePassword`: updates user passwords through Firebase Admin SDK.

## Prerequisites

- Git
- Flutter SDK compatible with Dart `^3.10.7`
- JDK `21`
- Docker and Docker Compose
- Node.js `20` and npm
- Firebase CLI for deploying Functions and Firebase rules
- A Firebase project and service account credentials for backend/scripts

## Secrets And Local Configuration

Secret files are intentionally not committed. Create or provide the following files locally:

- `backend/firebase-service-account.json`
- `scripts/service-account-key.json` or the `GOOGLE_APPLICATION_CREDENTIALS` environment variable
- `backend/environment/.env`
- `cms/.env.local`

Never commit `.env` files, service account keys, private keys, database volume data, build output, or `node_modules`.

## Local Database

```bash
cd backend/environment
cp .env.example .env
docker compose up -d
```

To start pgAdmin as well:

```bash
docker compose --profile tools up -d
```

The backend manages the database schema with Flyway. The `doan-data.sql` file is included as a SQL data/backup snapshot. If you import it manually, make sure your database host, port, user, and password match `backend/environment/.env`.

## Backend Setup

Place the Firebase service account key where the backend expects it:

```bash
copy path\to\firebase-service-account.json backend\firebase-service-account.json
```

Run the backend on Windows:

```bash
cd backend
.\mvnw.cmd spring-boot:run
```

Run the backend on Linux/macOS:

```bash
cd backend
./mvnw spring-boot:run
```

Default backend endpoints:

- API base URL: `http://localhost:8080/api/v1`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- Health check: `http://localhost:8080/actuator/health`

Common backend environment variables:

- `POSTGRES_DB`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_PORT`

## Flutter App Setup

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

For Android Emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

For a physical device, use the computer's LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://<LAN_IP>:8080
```

The app can also receive multiple API base URLs and try them in order:

```bash
flutter run --dart-define=API_BASE_URLS=http://127.0.0.1:8080,http://<LAN_IP>:8080
```

## Staff CMS Setup

Create the local environment file:

```bash
cd cms
copy .env.example .env.local
```

Update `cms/.env.local`:

```env
VITE_API_BASE_URL=http://localhost:8080/api/v1
VITE_FIREBASE_API_KEY=...
VITE_FIREBASE_AUTH_DOMAIN=...
VITE_FIREBASE_PROJECT_ID=...
VITE_FIREBASE_APP_ID=...
```

Run the CMS:

```bash
npm install
npm run dev
```

Build for production:

```bash
npm run build
```

## Firebase Functions

```bash
cd functions
npm install
npm run build
```

Deploy after logging in with Firebase CLI and selecting the correct project:

```bash
firebase deploy --only functions
```

Deploy Firestore and Storage rules:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## Initial Admin Account

The `scripts/init-admin.js` script uses Firebase Admin SDK to create or update the first admin account and its Firestore profile document.

Windows:

```bash
cd scripts
npm install
set GOOGLE_APPLICATION_CREDENTIALS=.\service-account-key.json
npm run init-admin
```

Linux/macOS:

```bash
cd scripts
npm install
export GOOGLE_APPLICATION_CREDENTIALS=./service-account-key.json
npm run init-admin
```

Change the default admin credentials after initial setup.

## Testing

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

## Notable API Areas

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

For the full API contract, start the backend and open `http://localhost:8080/swagger-ui.html`.

## Data Notes

- The primary schema is maintained through Flyway migrations `V1` through `V18`.
- `backend/environment/doan.backup` and `doan-data.sql` are project data/backup assets.
- Be careful when importing SQL snapshots into a database that already has migrated schema/data.
- `backend/environment/postgres/data/` is a local Docker volume and must not be committed.

## Git Hygiene

The root `.gitignore` excludes generated files and sensitive assets, including:

- `.env`, `.env.local`, and `.env.*` except `.env.example`
- service account files and private keys
- `node_modules/`
- Flutter, Android, and iOS build output
- Maven `target/`
- PostgreSQL data volumes
- test reports and caches
