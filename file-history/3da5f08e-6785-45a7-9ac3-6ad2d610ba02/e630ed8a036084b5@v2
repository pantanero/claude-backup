# Commit, Push, and Create PR

Analyze the current git changes, auto-generate a commit message and PR description, then execute the full workflow (commit → push → open PR to main).

## Workflow

1. **Inspect changes**: Run `git status` and `git diff` to see what's staged and unstaged
2. **Analyze**: Determine the nature of the changes (feature, fix, refactor, etc.)
3. **Generate**: Create a concise commit message and PR title/description based on the analysis
4. **Execute**:
   - Stage all relevant files with `git add`
   - Commit with the generated message
   - Push to remote
   - Create a PR to main with `gh pr create`

## Implementation

Run this immediately:

```bash
# 1. Check current state
git status
git diff --stat
git diff

# 2. Determine current branch
BRANCH=$(git rev-parse --abbrev-ref HEAD)
echo "Current branch: $BRANCH"

# 3. If on main, warn and exit
if [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
  echo "❌ Cannot commit directly to main/master. Create a feature branch first."
  exit 1
fi
```

Then analyze the diff output and generate:
- **Commit message**: Concise, follows conventional commits format (feat:, fix:, refactor:, etc.)
- **PR title**: First line of commit message (50 chars max)
- **PR description**: Summary of what changed and why

Finally execute:
```bash
git add .
git commit -m "<generated message>"
git push origin <branch>
gh pr create --base main --title "<pr title>" --body "<pr description>"
```

## Error Handling

- Exit if on main/master branch
- Exit if no changes detected
- Exit if push fails
- Show helpful error messages
