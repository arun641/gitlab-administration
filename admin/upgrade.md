# GitLab Upgrade Procedure (containerised CE)

GitLab must be upgraded along supported **upgrade paths** — do not jump across
major versions in one step. Check the official upgrade path tool for the exact
stops between your current and target version.

## Before

1. Note the current version: `docker exec gitlab gitlab-rake gitlab:env:info | grep Version`.
2. Take a full backup: `sudo ./backup.sh` (app data **and** `/etc/gitlab`).
3. Check background migrations are complete:
   `docker exec gitlab gitlab-rake db:migrate:status | grep -i down || echo clean`.

## Upgrade

1. Edit `docker-compose.yml` → bump the image tag to the **next allowed stop**.
2. `docker compose pull && docker compose up -d`.
3. Watch reconfigure/migrations: `docker logs -f gitlab`.
4. Wait for the healthcheck to pass: `./healthcheck.sh`.
5. Repeat for each stop until you reach the target version.

## After

- Confirm background migrations finished (as above).
- Smoke test: sign in, clone a repo, run a pipeline.
- Keep the pre-upgrade backup until the instance has been stable for a week.

## Rollback

Restore is version-specific — you can only restore a backup onto the **same**
GitLab version it was taken on. If an upgrade fails, redeploy the previous image
tag and restore the pre-upgrade backup.
