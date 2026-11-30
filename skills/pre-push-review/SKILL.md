---
name: pre-push-review
description: Pre-push quality gate and safety auditor for TIDNB. Checks for accidental debug prints, temporary test fixture leaks in production code, untracked file clutter, verifies conventional commit format, and executes the full sanity verification suite before pushing to remote develop or main.
metadata:
  namespace: tidnb
---

# Pre-Push Review — TIDNB Guardrail

This skill serves as the final local safety checkpoint before executing `git push origin <branch>`.

---

## 1. When to Use
- Immediately before pushing any commit to `develop` or `main`.
- To prevent accidental commits of debug logs, hardcoded secrets, or dirty test caches.
- To guarantee that CI will pass on remote GitHub Actions without failure.

---

## 2. Pre-Push Safety Audit Steps

### Step 1: Scan for Debug Artifacts
Search for unintended debug statements or temporary code left in `lib/`:
```bash
# Check for print statements in lib/
git grep -n "print(" lib/ || echo "No rogue print statements found."

# Check for debug flags or hardcoded test dates
git grep -n "kDebugMode" lib/domain/ || echo "No debug flags in domain."
```

### Step 2: Ensure Zero Telemetry / Network Leaks
Verify that no network requests leak user financial parameters:
```bash
# Verify no external tracking packages are imported in lib/
git grep -n "http" lib/domain/ || echo "Domain remains 100% offline."
```

### Step 3: Check Conventional Commits
Ensure recent commit messages conform to Conventional Commits:
```bash
git log -n 5 --oneline
```
Format must be: `<type>(<optional-scope>): <imperative subject>`

### Step 4: Run Automated Sanity Suite
Execute the full sanity runner:
```bash
./scripts/verify_sanity.sh
```
This executes:
1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze`
3. `flutter test --coverage`
4. `./scripts/coverage.sh` (validates >= 80% coverage threshold)

### Step 5: Check Git Remote & Upstream
Confirm you are pushing to the correct remote and branch:
```bash
git status
git remote -v
```

If all 5 steps pass cleanly:
```bash
git push origin <branch-name>
```
