#!/usr/bin/env bash
# Usage: ./setup-branch-rules.sh OWNER/REPO CI_CHECK_NAME
# Example: ./setup-branch-rules.sh HarryWillis0/my-repo "test"
#
# CI_CHECK_NAME is the job name from your GitHub Actions workflow.
# Requires: gh CLI authenticated with repo admin scope.

set -euo pipefail

REPO="${1:?Usage: $0 OWNER/REPO CI_CHECK_NAME}"
CI_CHECK="${2:?Usage: $0 OWNER/REPO CI_CHECK_NAME}"

echo "Configuring $REPO..."

# Rebase only, auto-delete merged branches
gh api "repos/$REPO" \
  --method PATCH \
  --field allow_rebase_merge=true \
  --field allow_squash_merge=false \
  --field allow_merge_commit=false \
  --field delete_branch_on_merge=true \
  --silent

echo "  merge strategy: rebase only, auto-delete branches"

# Main: PR required, CI required, no force-push, no deletion
gh api "repos/$REPO/rulesets" \
  --method POST \
  --header "Accept: application/vnd.github+json" \
  --input - <<EOF
{
  "name": "main protection",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["refs/heads/main"],
      "exclude": []
    }
  },
  "bypass_actors": [
    {
      "actor_id": 5,
      "actor_type": "RepositoryRole",
      "bypass_mode": "always"
    }
  ],
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "required_linear_history" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "required_status_checks": [
          { "context": "$CI_CHECK" }
        ],
        "strict_required_status_checks_policy": false
      }
    }
  ]
}
EOF

echo "  main: PR required, CI required ($CI_CHECK), force-push blocked"

# Feature branches: block force-push and deletion only
gh api "repos/$REPO/rulesets" \
  --method POST \
  --header "Accept: application/vnd.github+json" \
  --input - <<'EOF'
{
  "name": "feature branch protection",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["~ALL"],
      "exclude": ["refs/heads/main"]
    }
  },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" }
  ]
}
EOF

echo "  feature branches: force-push and deletion blocked"
echo "Done."
