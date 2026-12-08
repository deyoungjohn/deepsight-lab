#!/usr/bin/env bash
set -euo pipefail

# DeepSight Equities — Zero-Copy-Paste AWS Lightsail Operations CLI
# Runs from WSL against `ssh lightsail2` (overrideable via --host).

SSH_HOST="${SSH_HOST:-lightsail2}"
REPO_URL="${REPO_URL:-https://github.com/deyoungjohn/deepsight.git}"
LOCAL_ENV_FILE="${LOCAL_ENV_FILE:-$HOME/Projects/deepsight-lab/deepsight/.env}"
LOCAL_BACKUP_DIR="${LOCAL_BACKUP_DIR:-$HOME/Projects/deepsight-lab/backups}"
CONFIG_FILE="${CONFIG_FILE:-$HOME/.deepsight-lightsail.conf}"

DOMAIN=""
ACTION=""
LOG_LINES="80"
FOLLOW_LOGS="0"

# Load saved domain/host if present
if [ -f "$CONFIG_FILE" ]; then
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
fi

usage() {
  cat <<'EOF'
DeepSight Lightsail Ops CLI (targets `ssh lightsail2` by default)

Usage:
  lightsail-ops.sh <action> [options]

Actions:
  --deploy              First-time full setup (Node 20, Caddy HTTPS, clone, .env sync, systemd, build, test)
  --update              Pull latest main, clean build, typecheck, test, restart service & verify health
  --status              Check systemd (deepsight + caddy), deployed commit, local & HTTPS /api/health
  --logs [N]            Show last N lines of deepsight logs (default: 80; add --follow / -f to tail)
  --backup              Backup remote .env, Caddyfile, systemd unit & data/ and pull tarball locally
  --restart             Restart deepsight & caddy and verify health
  --smoke               Run `npm run smoke:stocks` directly on lightsail2
  --ssh                 Open interactive SSH session in ~/deepsight on lightsail2
  --help                Show this help message

Options:
  --domain <domain>     Custom domain (saved to ~/.deepsight-lightsail.conf on --deploy)
  --host <ssh-alias>    SSH config host alias (default: lightsail2)
  -f, --follow          Follow live logs (use with --logs)

Examples:
  lightsail-ops.sh --deploy --domain equities.yourdomain.com
  lightsail-ops.sh --update
  lightsail-ops.sh --status
  lightsail-ops.sh --logs 120 -f
  lightsail-ops.sh --backup
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --deploy)   ACTION="deploy" ;;
    --update)   ACTION="update" ;;
    --status)   ACTION="status" ;;
    --logs)
      ACTION="logs"
      if [ $# -ge 2 ] && [[ "$2" =~ ^[0-9]+$ ]]; then
        LOG_LINES="$2"
        shift
      fi
      ;;
    --backup)   ACTION="backup" ;;
    --restart)  ACTION="restart" ;;
    --smoke)    ACTION="smoke" ;;
    --ssh)      ACTION="ssh" ;;
    --domain)
      DOMAIN="${2:-}"
      shift
      ;;
    --host)
      SSH_HOST="${2:-lightsail2}"
      shift
      ;;
    -f|--follow) FOLLOW_LOGS="1" ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
  shift
done

if [ -z "$ACTION" ]; then
  usage
  exit 1
fi

save_config() {
  cat > "$CONFIG_FILE" <<EOF
SSH_HOST="$SSH_HOST"
DOMAIN="$DOMAIN"
EOF
  chmod 600 "$CONFIG_FILE"
}

run_ssh() {
  ssh -o BatchMode=no -o ConnectTimeout=10 "$SSH_HOST" "$@"
}

cmd_deploy() {
  if [ -z "$DOMAIN" ]; then
    echo "Error: --deploy requires --domain <your-domain.com>" >&2
    exit 1
  fi
  save_config

  echo "=== [1/6] Checking local .env for COINGECKO_PRO_API_KEY ==="
  local env_payload=""
  if [ -f "$LOCAL_ENV_FILE" ]; then
    env_payload="$(cat "$LOCAL_ENV_FILE")"
    echo "Found local .env at $LOCAL_ENV_FILE (will sync securely with chmod 600)."
  else
    echo "Warning: $LOCAL_ENV_FILE not found; remote .env will be left unchanged if present."
  fi

  echo "=== [2/6] Provisioning Node 20, Caddy, and git on $SSH_HOST ==="
  run_ssh "bash -s" <<'REMOTE_PROVISION'
set -euo pipefail
if ! command -v node >/dev/null 2>&1 || [ "$(node -v | sed 's/^v//' | cut -d. -f1)" -lt 20 ]; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi
if ! command -v caddy >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y debian-keyring debian-archive-keyring apt-transport-https curl git
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list >/dev/null
  sudo apt-get update -y
  sudo apt-get install -y caddy
fi
command -v git >/dev/null 2>&1 || sudo apt-get install -y git
echo "Node: $(node -v) | Caddy: $(caddy version | head -n1)"
REMOTE_PROVISION

  echo "=== [3/6] Cloning / updating $REPO_URL on $SSH_HOST ==="
  run_ssh "REPO_URL='$REPO_URL' bash -s" <<'REMOTE_CLONE'
set -euo pipefail
if [ -d "$HOME/deepsight/.git" ]; then
  cd "$HOME/deepsight"
  git fetch origin main
  git checkout main
  git pull --ff-only origin main
else
  git clone "$REPO_URL" "$HOME/deepsight"
fi
REMOTE_CLONE

  if [ -n "$env_payload" ]; then
    echo "=== [4/6] Syncing .env securely (chmod 600) ==="
    printf '%s\n' "$env_payload" | run_ssh "cat > \$HOME/deepsight/.env && chmod 600 \$HOME/deepsight/.env"
  else
    echo "=== [4/6] Skipping .env sync (no local .env found) ==="
  fi

  echo "=== [5/6] Building, testing, and installing systemd + Caddy ($DOMAIN) ==="
  run_ssh "DOMAIN='$DOMAIN' bash -s" <<'REMOTE_SETUP'
set -euo pipefail
APP_DIR="$HOME/deepsight"
RUN_USER="$(id -un)"
NODE_BIN="$(command -v node)"
cd "$APP_DIR"

npm ci
npm run clean
npm run build
npm run typecheck
npm test

sudo tee /etc/systemd/system/deepsight.service >/dev/null <<UNIT
[Unit]
Description=DeepSight Equities — Solana Tokenized Stocks Microstructure Terminal
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$RUN_USER
WorkingDirectory=$APP_DIR
Environment=NODE_ENV=production
Environment=HOST=127.0.0.1
Environment=PORT=8787
EnvironmentFile=$APP_DIR/.env
ExecStart=$NODE_BIN $APP_DIR/dist/src/server.js
Restart=always
RestartSec=3
NoNewPrivileges=true
PrivateTmp=true
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
UNIT

sudo systemctl daemon-reload
sudo systemctl enable deepsight
sudo systemctl restart deepsight

# Multi-site safe Caddy setup: NEVER overwrite existing /etc/caddy/Caddyfile!
sudo mkdir -p /etc/caddy/sites-enabled
if [ -f /etc/caddy/Caddyfile ]; then
  BACKUP_CADDY="/etc/caddy/Caddyfile.bak.$(date -u +%Y%m%d-%H%M%S)"
  sudo cp /etc/caddy/Caddyfile "$BACKUP_CADDY"
  echo "Backed up existing /etc/caddy/Caddyfile -> $BACKUP_CADDY"
else
  BACKUP_CADDY=""
  sudo touch /etc/caddy/Caddyfile
fi

sudo sed "s|YOUR_DOMAIN|$DOMAIN|g" "$APP_DIR/deploy/lightsail/Caddyfile" | sudo tee /etc/caddy/sites-enabled/deepsight.caddy >/dev/null

if ! sudo grep -qF "import /etc/caddy/sites-enabled/*.caddy" /etc/caddy/Caddyfile; then
  printf '\n# DeepSight Equities drop-in site block\nimport /etc/caddy/sites-enabled/*.caddy\n' | sudo tee -a /etc/caddy/Caddyfile >/dev/null
fi

if ! sudo caddy validate --config /etc/caddy/Caddyfile; then
  echo "ERROR: Caddy validation failed! Rolling back /etc/caddy/Caddyfile..." >&2
  sudo rm -f /etc/caddy/sites-enabled/deepsight.caddy
  [ -n "$BACKUP_CADDY" ] && sudo cp "$BACKUP_CADDY" /etc/caddy/Caddyfile
  exit 1
fi
sudo systemctl enable caddy
sudo systemctl reload caddy || sudo systemctl restart caddy
REMOTE_SETUP

  echo "=== [6/6] Verifying local & HTTPS endpoints ==="
  sleep 2
  run_ssh "curl -fsS http://127.0.0.1:8787/api/health"
  echo ""
  if curl -fsS --max-time 12 "https://$DOMAIN/api/health" >/dev/null 2>&1; then
    echo "[OK] Public HTTPS live: https://$DOMAIN/api/health"
    curl -fsS "https://$DOMAIN/api/health"
    echo ""
  else
    echo "[INFO] Local service is healthy. If DNS A-record was just updated, HTTPS at https://$DOMAIN will activate automatically once DNS propagates."
  fi
}

cmd_update() {
  echo "=== Updating DeepSight on $SSH_HOST ==="
  run_ssh "bash -s" <<'REMOTE_UPDATE'
set -euo pipefail
cd "$HOME/deepsight"
git fetch origin main
git checkout main
git pull --ff-only origin main
npm ci
npm run clean
npm run build
npm run typecheck
npm test
sudo systemctl restart deepsight
sleep 2
curl -fsS http://127.0.0.1:8787/api/health
echo ""
echo "Deployed commit: $(git rev-parse --short HEAD) — $(git log -1 --pretty=%s)"
REMOTE_UPDATE
  if [ -n "$DOMAIN" ]; then
    echo "Public URL: https://$DOMAIN/app/stocks"
  fi
}

cmd_status() {
  echo "=== DeepSight Status on $SSH_HOST ==="
  run_ssh "bash -s" <<'REMOTE_STATUS'
set -euo pipefail
echo "--- Git ---"
git -C "$HOME/deepsight" log -n 1 --oneline || true
echo "--- Systemd ---"
systemctl is-active deepsight && echo "deepsight: ACTIVE" || echo "deepsight: INACTIVE"
systemctl is-active caddy && echo "caddy: ACTIVE" || echo "caddy: INACTIVE"
systemctl show deepsight --property=ActiveEnterTimestamp,MemoryCurrent --no-pager || true
echo "--- Local Health ---"
curl -fsS http://127.0.0.1:8787/api/health || echo "Local health check failed"
echo ""
REMOTE_STATUS

  if [ -n "$DOMAIN" ]; then
    echo "--- Public HTTPS ($DOMAIN) ---"
    curl -fsS --max-time 10 "https://$DOMAIN/api/health" || echo "HTTPS health check failed"
    echo ""
  fi
}

cmd_logs() {
  if [ "$FOLLOW_LOGS" = "1" ]; then
    run_ssh "sudo journalctl -u deepsight -n $LOG_LINES -f --no-pager"
  else
    run_ssh "sudo journalctl -u deepsight -n $LOG_LINES --no-pager"
  fi
}

cmd_backup() {
  local ts
  ts="$(date -u +"%Y%m%d-%H%M%S")"
  local archive="deepsight-backup-${ts}.tar.gz"
  mkdir -p "$LOCAL_BACKUP_DIR"

  echo "=== Creating remote backup on $SSH_HOST ($archive) ==="
  run_ssh "ARCHIVE='$archive' bash -s" <<'REMOTE_BACKUP'
set -euo pipefail
mkdir -p "$HOME/deepsight-backups"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

[ -f "$HOME/deepsight/.env" ] && cp "$HOME/deepsight/.env" "$TMP_DIR/deepsight.env"
[ -f /etc/caddy/Caddyfile ] && sudo cp /etc/caddy/Caddyfile "$TMP_DIR/Caddyfile"
[ -f /etc/systemd/system/deepsight.service ] && sudo cp /etc/systemd/system/deepsight.service "$TMP_DIR/deepsight.service"
[ -d "$HOME/deepsight/data" ] && cp -r "$HOME/deepsight/data" "$TMP_DIR/data"
git -C "$HOME/deepsight" rev-parse HEAD > "$TMP_DIR/commit.txt" 2>/dev/null || true

sudo chown -R "$(id -un):$(id -gn)" "$TMP_DIR"
tar -czf "$HOME/deepsight-backups/$ARCHIVE" -C "$TMP_DIR" .
chmod 600 "$HOME/deepsight-backups/$ARCHIVE"
ls -lh "$HOME/deepsight-backups/$ARCHIVE"
REMOTE_BACKUP

  echo "=== Downloading backup to $LOCAL_BACKUP_DIR/$archive ==="
  scp "$SSH_HOST:~/deepsight-backups/$archive" "$LOCAL_BACKUP_DIR/$archive"
  chmod 600 "$LOCAL_BACKUP_DIR/$archive"
  ls -lh "$LOCAL_BACKUP_DIR/$archive"
}

cmd_restart() {
  echo "=== Restarting deepsight & caddy on $SSH_HOST ==="
  run_ssh "sudo systemctl restart deepsight && sudo systemctl reload caddy && sleep 2 && curl -fsS http://127.0.0.1:8787/api/health && echo ''"
}

cmd_smoke() {
  echo "=== Running live stock smoke test on $SSH_HOST ==="
  run_ssh "cd \$HOME/deepsight && npm run smoke:stocks"
}

cmd_ssh() {
  ssh -t "$SSH_HOST" "cd \$HOME/deepsight && exec \$SHELL -l"
}

case "$ACTION" in
  deploy)  cmd_deploy ;;
  update)  cmd_update ;;
  status)  cmd_status ;;
  logs)    cmd_logs ;;
  backup)  cmd_backup ;;
  restart) cmd_restart ;;
  smoke)   cmd_smoke ;;
  ssh)     cmd_ssh ;;
esac
