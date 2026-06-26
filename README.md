# utils

Reusable scripts for bootstrapping machines and repos.

## Structure

- `git/` — repo setup, branch rules, GitHub config
- `macos/` — machine setup, aliases, shell config

## Usage

Scripts are standalone executables. Make one runnable and call it directly:

```bash
chmod +x git/setup-branch-rules.sh
./git/setup-branch-rules.sh OWNER/REPO CI_CHECK_NAME
```

## Scripts

### `git/setup-branch-rules.sh`

Configures a GitHub repo with opinionated defaults:
- Rebase-only merge strategy
- Auto-delete branches on merge
- Main branch protection: PR required, CI required, no force-push
- Feature branches: no force-push, no deletion

**Requires:** `gh` CLI authenticated with repo admin scope.

```bash
./git/setup-branch-rules.sh HarryWillis0/my-repo "test"
```
