---
name: pr-summary
description: Inspects current branch changes against develop or git staged diff, categorizes modifications by architectural layer (Presentation, Domain Engine, Data/SQLite, State, Native Android/iOS, Docs), highlights financial formula or behavioral dampener changes, and drafts an executive PR summary.
metadata:
  namespace: tidnb
---

# PR Summary Generator — TIDNB

This skill extracts the exact semantic changes between the current branch and `develop`, categorizes them cleanly by architectural layer, and creates an editorial changelog.

---

## 1. When to Use
- You want a quick summary of what was changed in your current branch.
- You need a structured breakdown of commits and file changes to paste into a PR or release note.
- You want to highlight critical mathematical or database schema alterations for reviewers.

---

## 2. Extraction Commands

Run these commands to inspect the diff against `origin/develop`:
```bash
# 1. Summary of changed files
git diff --stat origin/develop...HEAD

# 2. Detailed patch of key domain or data logic
git diff origin/develop...HEAD -- lib/domain/ lib/data/

# 3. List of commit messages in this branch
git log --oneline origin/develop..HEAD
```

---

## 3. Layer Categorization Guidelines

When analyzing the diff, group modifications under these specific categories:

1. **Domain Engine & Models (`lib/domain/`):**
   - Did any formula change ($I_{net}, E_{fixed}, H_{free}, C_{free}, R_{hour}, R_{day}$)?
   - Were verdict criteria modified (`EMI TRAP`, `DUST COLLECTOR`, `FANTASY SELF`, `LEGIT NEED`)?
   - Were adaptive cooling-off dampeners altered (late-night +48h, repeat category penalty)?
2. **State & Orchestration (`lib/state/`):**
   - Did `TidnbController` lifecycle or exposed properties change?
3. **Data & Persistence (`lib/data/`):**
   - Were any SQLite schema changes or migrations added (`tidnb_database.dart`)?
   - Were queries or repository caching rules updated?
4. **Presentation & Surfaces (`lib/presentation/`):**
   - Surface 1 (Home Screen / Hero Metric / Active Vault cards).
   - Surface 2 (Vault & Trends Drawer / Ghost Portfolio / Impulse Insights).
   - Surface 3 (15-Second Logging Bottom Sheet).
5. **Platform Native (`android/`, `ios/`):**
   - Android Share Sheet intent filters or Gradle configs.
   - iOS Share Extension Swift bridges or App Group configs.
6. **Testing & QA (`test/`, `scripts/`):**
   - Unit tests, widget tests, mocks, test fixtures, coverage delta.

---

## 4. Output Format

Generate the summary in this clean Markdown structure:

```markdown
### Summary of Changes in `<branch-name>`

#### 🎯 Goal & Overview
[High-level summary of the user problem or architectural enhancement]

#### 🏗️ Architecture & Layer Breakdown
- **Domain:** [Formulas / models updated]
- **State:** [Controller methods added or modified]
- **Data / SQLite:** [Database migrations / repository changes]
- **Presentation:** [Surfaces 1, 2, or 3 affected]
- **Platform:** [Android / iOS native modifications]

#### 🧪 Test Coverage Delta
- Tests added: [Number of new unit / widget tests]
- Current Coverage: [Coverage % from ./scripts/coverage.sh]

#### ⚠️ Reviewer Attention Items
[Highlight any breaking changes, schema migrations, or subtle math edge cases]
```
