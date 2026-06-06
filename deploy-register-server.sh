#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/var/www/html"
ROUTE_DIR="${APP_DIR}/register"

echo "[1/4] Install Apache2"
sudo apt-get update
sudo apt-get install -y apache2

echo "[2/4] Start Apache2"
sudo systemctl enable apache2 >/dev/null 2>&1 || true
sudo systemctl start apache2

echo "[3/4] Create Register page"
sudo mkdir -p "${ROUTE_DIR}"

sudo tee "${APP_DIR}/index.html" >/dev/null <<'HTML'
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Register Server</title>
    <style>
      body { margin: 0; font-family: Arial, sans-serif; background: #f8fafc; color: #0f172a; }
      main { max-width: 900px; margin: 80px auto; padding: 32px; text-align: center; }
      .card { background: white; border: 1px solid #e2e8f0; border-radius: 18px; padding: 32px; box-shadow: 0 10px 30px rgba(15, 23, 42, .08); }
      .badge { display: inline-block; padding: 8px 14px; border-radius: 999px; background: #ede9fe; color: #6d28d9; font-weight: 700; }
    </style>
  </head>
  <body>
    <main>
      <div class="card">
        <div class="badge">Register Server</div>
        <h1>Register Page</h1>
        <p>ALB routed this request to the Register EC2 instance.</p>
      </div>
    </main>
  </body>
</html>
HTML

sudo cp "${APP_DIR}/index.html" "${ROUTE_DIR}/index.html"

echo "[4/4] Restart Apache2"
sudo systemctl restart apache2

echo "Register server ready: http://<ALB-DNS>/register"

