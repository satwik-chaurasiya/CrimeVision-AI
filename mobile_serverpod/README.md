# CrimeVision AI — iOS & Android Mobile App (Flutter + Serverpod)

Cross-platform iOS & Android forensic intelligence app powered by **Flutter 3.50+** and **Serverpod 4.2.0**, integrated with the existing Python AI & PDF compute worker in [`../backend/`](../backend/).

## Architecture

- **Flutter Client (`crimevision/crimevision_flutter`)**: MVVM + Repository + Service architecture, dark & light forensic themes (`Fira Sans` + `Fira Code`), adaptive `LayoutBuilder` shell (`NavigationBar` on phones, `NavigationRail` on tablets/landscape), interactive 3D Crime Scene projection canvas, streaming reconstruction progress, grounded forensic chat, and native iOS/Android file picking & PDF export.
- **Serverpod Server (`crimevision/crimevision_server`)**: PostgreSQL persistence (`cases`, `evidence_items`, `chat_messages`, `contact_submissions`), `serverpod_auth_idp` email+password auth, Serverpod private cloud storage, and typed RPC/WebSocket streaming endpoints delegating ML/CV/Audio/PDF jobs to the Python worker via `X-Service-Token`.
- **Python AI Worker (`../backend`)**: Internal `/api/internal/*` routes executing `VisionService`, `VideoService`, `AudioService`, `FusionService`, and `ReportService`.

## Running Locally

### 1. Start the Python AI Worker
```powershell
cd backend
py -3 app.py
```
By default, development mode accepts `X-Service-Token: dev-crimevision-internal-token` (configure `INTERNAL_SERVICE_TOKEN` in `.env` for custom or production environments).

### 2. Start the Serverpod Server
```powershell
cd mobile_serverpod\crimevision\crimevision_server
dart bin/main.dart --apply-migrations
```
*(In development, `config/development.yaml` uses Serverpod's embedded PostgreSQL `dataPath` or can point to Docker / external PostgreSQL.)*

### 3. Run the Flutter App (Android / iOS)
```powershell
cd mobile_serverpod\crimevision\crimevision_flutter
flutter run
```
- **Android Emulator**: `localhost` in `assets/config.json` automatically resolves to `10.0.2.2:8080`.
- **Physical Device**: pass `--dart-define=SERVER_URL=http://<YOUR_LAN_IP>:8080/`.
- **Android Studio SDK Note**: If `flutter doctor` reports `cmdline-tools component is missing`, open Android Studio **Settings -> Languages & Frameworks -> Android SDK -> SDK Tools**, install **Android SDK Command-line Tools (latest)**, and run `flutter doctor --android-licenses`.

## Always-On 24/7 Cloud Deployment

### Option A: Serverpod Cloud (Recommended for Serverpod Backend)
1. Open PowerShell in `mobile_serverpod\crimevision\crimevision_server` and sign in / initialize Serverpod Cloud:
   ```powershell
   cd mobile_serverpod\crimevision\crimevision_server
   serverpod cloud login
   serverpod cloud launch
   ```
   *(Commit the generated `scloud.yaml` if using GitHub Actions via `../.github/workflows/serverpod-cloud-deploy.yml`.)*
2. Configure the Python AI worker secrets in Serverpod Cloud (matching `INTERNAL_SERVICE_TOKEN` on your Python worker, e.g. `https://crimevision-ai-5j85.onrender.com`):
   ```powershell
   serverpod cloud secret create pythonWorkerUrl https://crimevision-ai-5j85.onrender.com
   serverpod cloud secret create pythonWorkerToken <YOUR_INTERNAL_SERVICE_TOKEN>
   serverpod cloud deploy
   ```
3. Build your APK with the Serverpod Cloud URL printed by `serverpod cloud launch` / `serverpod cloud deploy`:
   ```powershell
   cd ..\..\..
   .\mobile_serverpod\build_apk.ps1 -ServerUrl "https://<your-project>.serverpod.space"
   ```

### Option B: Render Blueprint (`../render.yaml`)
1. Push the repository to GitHub.
2. In the **Render Dashboard**, click **New + -> Blueprint** and select this repository (`render.yaml` provisions `crimevision-db` PostgreSQL, `crimevision-ai` Python worker, and `crimevision-serverpod` Serverpod backend).
3. When prompted (or in **Environment** for both services):
   - Set the exact same random secret for `INTERNAL_SERVICE_TOKEN` on **both** `crimevision-ai` and `crimevision-serverpod`.
   - Set `PYTHON_WORKER_URL` on `crimevision-serverpod` to your `crimevision-ai` URL (e.g., `https://crimevision-ai.onrender.com`).
   - Set `SERVERPOD_API_SERVER_PUBLIC_HOST` on `crimevision-serverpod` to your Serverpod hostname (e.g., `crimevision-serverpod.onrender.com`).
   - *(Note: Render's `free` plan sleeps after 15 minutes of inactivity; upgrade both web services to Starter or higher for 24/7 zero-sleep uptime.)*

### Option C: Any Linux VPS / Docker Host (`docker-compose.cloud.yml`)
```bash
cd mobile_serverpod
cp .env.cloud.example .env.cloud
# Edit .env.cloud with strong passwords/secrets and your public domain or VPS IP
docker compose -f docker-compose.cloud.yml --env-file .env.cloud up -d --build
```
Put Nginx or Caddy with HTTPS in front of port `8080` (supporting WebSockets for `watchCaseAnalysis`).

### Rebuild & Share the Android APK
```powershell
cd mobile_serverpod\crimevision\crimevision_flutter
flutter build apk --release "--dart-define=SERVER_URL=https://your-serverpod-domain.com/"
```
Distribute `build\app\outputs\flutter-apk\app-release.apk`.

