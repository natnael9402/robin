#!/bin/bash
set -e

echo "==================================="
echo " Paxora Lab — VPS Setup"
echo "==================================="

# 1. Install Docker
if ! command -v docker &> /dev/null; then
    echo "[1/4] Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    systemctl enable docker
    systemctl start docker
else
    echo "[1/4] Docker already installed"
fi

# 2. Install Docker Compose plugin
if ! docker compose version &> /dev/null; then
    echo "[2/4] Installing Docker Compose plugin..."
    apt-get update && apt-get install -y docker-compose-plugin
else
    echo "[2/4] Docker Compose already installed"
fi

# 3. Install PostgreSQL client (for dump restore)
if ! command -v psql &> /dev/null; then
    echo "[3/4] Installing PostgreSQL client..."
    apt-get update && apt-get install -y postgresql-client
else
    echo "[3/4] PostgreSQL client already installed"
fi

# 4. Check for .env
if [ ! -f .env ]; then
    echo "[4/4] No .env found! Copying from production.env.example..."
    cp production.env.example .env
    echo ">>> EDIT .env WITH YOUR SECRETS BEFORE STARTING <<<"
    echo ">>> Run: nano .env"
    exit 1
else
    echo "[4/4] .env found"
fi

echo ""
echo "==================================="
echo " Setup Complete! Next steps:"
echo "==================================="
echo ""
echo "1. Edit .env with your secrets:"
echo "   nano .env"
echo ""
echo "2. Build & start all services:"
echo "   docker compose up -d --build"
echo ""
echo "3. Restore the database (first time only):"
echo "   sleep 5"
echo "   docker exec -i robin-db psql -U postgres -d base_trade_prod < full_dump.sql"
echo ""
echo "   After restoring a dump, re-apply the email migration and restart the API:"
echo "   docker exec robin-ol ./node_modules/.bin/prisma migrate deploy"
echo "   docker compose restart ol"
echo "   (Normal restarts apply migrations automatically.)"
echo ""
echo "4. Open Nginx Proxy Manager admin:"
echo "   http://YOUR_VPS_IP:81"
echo "   Login: admin@paxoralab.pro / NPM_ADMIN_PASSWORD from .env"
echo ""
echo "5. In NPM, add 4 Proxy Hosts:"
echo "   - paxoralab.pro / www.paxoralab.pro  -> robin-frontend:3000"
echo "   - paxoralab.io / www.paxoralab.io    -> robin-paxora:3000"
echo "   - admin.paxoralab.pro / .io          -> robin-admin:3001"
echo "   - api.paxoralab.pro / .io            -> robin-ol:4000"
echo "   Enable SSL (Request new Let's Encrypt cert) for each"
echo ""
echo "6. DNS Records (point to VPS IP 201.58.230.43):"
echo "   A  @       -> 201.58.230.43   (paxoralab.pro and paxoralab.io)"
echo "   A  www     -> 201.58.230.43   (paxoralab.pro and paxoralab.io)"
echo "   A  admin   -> 201.58.230.43   (paxoralab.pro)"
echo "   A  api     -> 201.58.230.43   (paxoralab.pro)"
echo ""
echo "7. Set up email for the sender in .env:"
echo "   - Keep the existing working Hostinger mailbox or create a new one"
echo "   - Update SMTP_USER / EMAILS_FROM_EMAIL / SMTP_PASSWORD in .env"
echo ""
echo "Done! No certbot, no nginx config needed."
