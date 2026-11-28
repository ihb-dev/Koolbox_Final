# KOOLBOX - Testing Guide

## Quick Start (5 minutes)

### Step 1: Pull latest
    cd C:\Koolbox_Final
    git pull origin main

### Step 2: Start emulators (Window 1)
    cd C:\Koolbox_Final\Koolbox
    START_TESTING.bat

Wait for: All emulators ready!

### Step 3: Run apps (Window 2+)

Customer:
    cd C:\Koolbox_Final\Koolbox\customer
    flutter run --debug --dart-define=USE_EMULATORS=true

Restaurant:
    cd C:\Koolbox_Final\Koolboxestaurant
    flutter run --debug --dart-define=USE_EMULATORS=true

Driver:
    cd C:\Koolbox_Final\Koolbox\driver
    flutter run --debug --dart-define=USE_EMULATORS=true

For physical phone (not Android emulator AVD):
    flutter run --debug --dart-define=USE_EMULATORS=true --dart-define=EMULATOR_HOST=192.168.1.xxx
    (find your PC IP with: ipconfig)

### Step 4: Create test accounts in each app

| App | Email | Role |
|-----|-------|------|
| Customer | customer@test.com | Customer |
| Restaurant | resto@test.com | Owner |
| Driver | driver@test.com | Driver |

If EMAIL_EXISTS: use customer2@test.com etc.

### Step 5: Test complete order flow
1. Customer: browse restaurants, add to cart, place order
2. Restaurant: see incoming order, accept, mark ready, assign driver
3. Driver: accept assignment, pickup, report delivered
4. Customer: order status updates in real-time

### Step 6: Run automated tests
    cd C:\Koolbox_Final\Koolbox\customerunctions
    npm test         (29 unit tests)
    npm run test:rules  (15 rules tests)

## Troubleshooting

| Problem | Fix |
|---------|------|
| EADDRNOTAVAIL ::1 | Fixed: uses 127.0.0.1 only |
| EMAIL_EXISTS | Use different email or restart emulator |
| Cannot connect | Ensure emulators are running BEFORE starting apps |
| CONFIGURATION_NOT_FOUND | Make sure you pass --dart-define=USE_EMULATORS=true |
