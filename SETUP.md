# Tawsela - Multi-Vendor Marketplace

## Quick Start

### Prerequisites
- PHP 8.2+, Composer, Laravel 11
- SQLite (dev) or PostgreSQL (production)
- Flutter SDK 3.2+

### Backend Setup

```bash
cd backend

# 1. Install dependencies
composer install

# 2. Database (SQLite for dev)
touch database/database.sqlite
cp .env.example .env
# Edit .env to set DB_CONNECTION=sqlite
# Remove/comment out DB_HOST, DB_PORT, DB_DATABASE, DB_USERNAME, DB_PASSWORD

# 3. Generate key & storage link
php artisan key:generate
php artisan storage:link

# 4. Run migrations + seed demo data
php artisan migrate --seed

# 5. Start dev server
php artisan serve

# For Paymob webhook testing:
# ngrok http 8000
```

### Flutter Frontend Setup

```bash
cd flutter_app

flutter pub get

# Update API URL in lib/core/constants/constants.dart:
# Android emulator: http://10.0.2.2:8000/api
# iOS simulator:    http://localhost:8000/api
# Real device:      http://<YOUR_IP>:8000/api

flutter run
```

## Demo Credentials (after seeding)

| Role | Email | Password |
|------|-------|----------|
| Vendor | vendor@demo.com | password |
| Customer | customer@demo.com | password |
| Admin | admin@demo.com | password |

## API Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /api/auth/register | No | Register (customer/vendor) |
| POST | /api/auth/login | No | Login |
| POST | /api/auth/logout | Yes | Logout |
| GET | /api/auth/me | Yes | Get current user |
| GET | /api/items | Yes | Browse items (search, filter) |
| POST | /api/items | Vendor | Create item |
| GET | /api/items/{id} | Yes | Show item |
| GET | /api/categories | Yes | List categories |
| GET | /api/addresses | Yes | User addresses |
| POST | /api/addresses | Yes | Create address |
| GET | /api/orders | Yes | List orders |
| POST | /api/orders | Yes | Create order |
| GET | /api/orders/{id} | Yes | Order details |
| POST | /api/orders/{id}/complete | Customer | Confirm delivery |
| POST | /api/orders/paymob-webhook | No | Paymob payment webhook |
| GET | /api/wallet | Vendor | Wallet balance |

## Project Structure

```
Tawsela-App/
├── backend/              # Laravel API
│   ├── app/
│   │   ├── Http/Controllers/Api/  # Auth, Items, Orders, Wallet
│   │   ├── Http/Middleware/       # IsVendor
│   │   ├── Http/Requests/         # Validation
│   │   ├── Http/Resources/        # API Resources
│   │   ├── Models/                # 8 Eloquent models
│   │   ├── Services/              # PaymobService
│   │   └── Jobs/                  # ProcessPaymobWebhook
│   ├── database/
│   │   ├── migrations/            # 9 migrations (8 custom + sanctum)
│   │   └── seeders/               # Demo data
│   ├── routes/api.php             # API routes
│   └── tests/Feature/             # Pest feature tests
│
├── flutter_app/          # Flutter App
│   ├── lib/
│   │   ├── core/                  # API, theme, constants
│   │   ├── models/                # Data models
│   │   ├── providers/             # State management
│   │   ├── screens/               # Auth, Customer, Vendor
│   │   ├── widgets/               # Reusable widgets
│   │   └── l10n/                  # Arabic strings
│   └── test/
│
└── SETUP.md
```
