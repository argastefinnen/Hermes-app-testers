# Hermes-app-testers

AI testers for Filip's iPhone apps: each tester is a Claude Code agent with its own iOS
Simulator on a GitHub macOS runner, plays a persona and writes a bug report with
screenshots. A trimmed copy of
[pierridotite/mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers)
(MIT, see `LICENSE` and `NOTICE`; upstream commit 9c921cb, 2026-12-14).

**Public on purpose:** GitHub's macOS runners are free on public repos (a private repo
bills each macOS minute ten times). Nothing readable leaves the runner: builds, logs,
screenshots and reports are encrypted with `results_public.pem` before upload, and only
Hermes holds the private key. The app source stays private and is checked out with a
read-only deploy key.

## Files
- `.github/workflows/agent-testers.yml`: upstream's workflow; two changes: the app checkout
  takes `ssh-key: secrets.SOURCE_DEPLOY_KEY` (read-only deploy key of the app repo), and AXe
  is pinned to 2.2.0 (sha256-checked), because 2.3.0 refused nearly every tap on the iOS 26.2
  simulators (run 49984200063).
- `.github/workflows/app-checks.yml`: scripted checks without AI (no model credit): runs the private app
  repo's own `tools/ci/core.sh` (Linux) and `tools/ci/ui.sh` (simulators), output encrypted. Start with
  `tools/gh-testers checks source_repo=... ref=<sha> core=true ui=true`.
- `apps/materialkalkylator/`: `project.yml` (XcodeGen) + `build.sh`, which build a
  Simulator `.app` from the SwiftPM/xtool project. The app repo itself is unchanged.
- `briefs/materialkalkylator.md`: the testers' mission (one site workflow end to end).
- `personas.json`: upstream's personas plus `handskar` (gloves, largest standard text,
  light) and `planerare` (careful planner, Senaste and Projekt, dark), Swedish, iPhone 17 Pro Max.
- `tools/gh-testers`: the only Actions API calls Hermes makes (secrets, dispatch, runs,
  artifact download, public job logs), fixed to this repo. Needs `.venv` with PyNaCl (not in git).
- `tools/decrypt.sh`: decrypts the downloaded artifacts.
- `scripts/`, `AGENT_BRIEF.md`, `briefs/`: upstream, unchanged except the local map dashboard (`scripts/dashboard*.py`), left out, and
  `scripts/ios/gesture.sh`, which retries a refused AXe input once and logs the `--verbose`
  receipt to `results/<persona>/axe-errors.log`.

## Secrets (Actions)
- `CLAUDE_CODE_OAUTH_TOKEN`: Filip's `claude setup-token`, set by him in the web UI.
- `ARTIFACT_PASSPHRASE`: random, encrypts the built app between jobs.
- `SOURCE_DEPLOY_KEY`: private half of the read-only deploy key "Hermes-app-testers" on
  Hermes-materialkalkylator-app (no local copy kept).

## Run
```
.venv/bin/python tools/gh-testers dispatch source_repo=argastefinnen/Hermes-materialkalkylator-app \
  app_dir=. app_id=se.pelto.materialkalkylator android_personas=none ios_personas=handskar,planerare \
  brief=briefs/materialkalkylator.md 'ios_build=bash "$GITHUB_WORKSPACE/apps/materialkalkylator/build.sh"' \
  ios_app_path=build/Materialkalkylator.app
.venv/bin/python tools/gh-testers runs
.venv/bin/python tools/gh-testers download <run id> runs/<run id>
bash tools/decrypt.sh runs/<run id>
```
Downloaded reports go to `runs/` and `reports/<date>/` (both git-ignored: they stay on the host).

## Status
Set up 2026-12-16 (W51); first run on Materialkalkylator 1.5.3.
