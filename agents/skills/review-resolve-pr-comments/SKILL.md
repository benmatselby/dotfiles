---
name: bms:review-resolve-pr-comments
description: Review open review comments on a GitHub PR, agree a fix with the user, apply the change, commit, push, and mark the thread resolved.
---

# Resolve PR Review Comments

GitHub wrapper around `bms:review-address-comments`. This skill fetches unresolved PR threads, hands each to the baseline fix loop, then pushes and resolves the thread.

## Arguments

- `<PR-URL>`: The GitHub PR URL to inspect (e.g., <https://github.com/org/repo/pull/123>)

If no PR URL is provided, prompt the user to provide one.

## Prerequisites

- `gh` CLI installed and authenticated

## Workflow

### 1. Fetch open review comments

Fetch review threads via GraphQL. This gives resolution status and the thread node ID needed later:

```bash
gh api graphql -f query='
{
  repository(owner: "<owner>", name: "<repo>") {
    pullRequest(number: <number>) {
      reviewThreads(first: 20) {
        nodes {
          id
          isResolved
          comments(first: 1) {
            nodes {
              databaseId
              body
              path
              line
            }
          }
        }
      }
    }
  }
}'
```

Filter to threads where `isResolved: false`. If none, report "No open review comments" and exit.

For full comment detail, fetch via the REST API:

```bash
gh api repos/<owner>/<repo>/pulls/<number>/comments
gh api repos/<owner>/<repo>/pulls/<number>/reviews/<review-id>/comments
```

Use the `gh` CLI for all GitHub interaction (fetch, checkout, resolve, replies). Do not use GitHub MCP tools or raw `curl`.

### 2. Check out the PR branch

```bash
gh pr checkout <PR-URL>
```

`gh pr checkout` may leave you in a detached HEAD state if the branch is from a fork. Check with `git status` and identify the correct remote and branch name for pushing.

### 3. Hand off to `bms:review-address-comments`

Pass each unresolved thread as a finding (path:line, reviewer comment, suggestion). The baseline skill handles present, agree, apply, commit, one at a time. Keep the thread node ID alongside each finding.

### 4. Push

After each commit, check `git status` for the push target. If in detached HEAD state, push explicitly:

```bash
git push <remote> HEAD:refs/heads/<branch-name>
```

Identify the remote with `git remote -v`. Push to the upstream org remote (not a personal fork) unless the PR originates from a fork.

### 5. Resolve the thread

```bash
gh api graphql -f query='
mutation {
  resolveReviewThread(input: {threadId: "<thread-node-id>"}) {
    thread {
      isResolved
    }
  }
}'
```

Confirm `"isResolved": true`. Prefix any replies with [AI generated response].

### 6. Report back

- Which comment was addressed and how
- The commit message
- That the thread is resolved

Then continue with the next unresolved thread.

## Notes

- Only resolve a thread **after** the fix has been committed and pushed successfully.
- If the push fails due to remote mismatch, use `git remote -v` and push to the target explicitly.
- If there is an "AI Prompts" section on the PR, update it with the new prompts/answers from this session.
