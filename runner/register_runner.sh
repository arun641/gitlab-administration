#!/usr/bin/env bash
#
# register_runner.sh — register a GitLab Runner using the Docker executor.
# Installs the runner container if not already present.
#
#   register_runner.sh --url https://gitlab.example.com/ --token <t> [--tag docker,linux]
#
set -euo pipefail

URL=""; TOKEN=""; TAGS="docker,linux"; NAME="docker-runner"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --url)   URL="$2"; shift 2 ;;
        --token) TOKEN="$2"; shift 2 ;;
        --tag)   TAGS="$2"; shift 2 ;;
        --name)  NAME="$2"; shift 2 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done
[[ -z "$URL" || -z "$TOKEN" ]] && { echo "--url and --token are required" >&2; exit 1; }
command -v docker >/dev/null || { echo "docker not found" >&2; exit 1; }

# Start the runner container (idempotent).
if ! docker ps -a --format '{{.Names}}' | grep -qx gitlab-runner; then
    echo "starting gitlab-runner container..."
    docker run -d --name gitlab-runner --restart always \
        -v /srv/gitlab-runner/config:/etc/gitlab-runner \
        -v /var/run/docker.sock:/var/run/docker.sock \
        gitlab/gitlab-runner:latest
fi

echo "registering runner '${NAME}'..."
docker exec gitlab-runner gitlab-runner register \
    --non-interactive \
    --url "$URL" \
    --registration-token "$TOKEN" \
    --executor docker \
    --docker-image "alpine:3.20" \
    --description "$NAME" \
    --tag-list "$TAGS" \
    --run-untagged="false" \
    --locked="false"

echo "runner registered. Verify in GitLab > Settings > CI/CD > Runners."
