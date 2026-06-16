# gitlab-administration

Self-hosted **GitLab** setup and day-2 administration: containerised install,
**CI/CD pipeline templates, runner management, and admin runbooks** (backup,
health checks, upgrades).

## Layout

```
docker-compose.yml        # self-hosted GitLab CE (containerised)
runner/
  register_runner.sh      # register a Docker executor runner
ci-templates/
  .gitlab-ci.yml          # sample pipeline: lint -> build -> test -> deploy
admin/
  backup.sh               # application + config backup with retention
  healthcheck.sh          # readiness/liveness + background job checks
  upgrade.md              # safe upgrade procedure
```

## Bring GitLab up

```bash
export GITLAB_HOME=/srv/gitlab
docker compose up -d
# first-run root password:
docker exec -it gitlab grep 'Password:' /etc/gitlab/initial_root_password
```

## Register a runner

```bash
sudo ./runner/register_runner.sh \
  --url https://gitlab.example.com/ \
  --token <registration-token> \
  --tag docker,linux
```

## Day-2 admin

```bash
sudo ./admin/backup.sh          # tar app data + /etc/gitlab, keep last 7
./admin/healthcheck.sh          # hits readiness/liveness endpoints
```

See `admin/upgrade.md` for the zero-surprise upgrade steps.

## License

MIT
