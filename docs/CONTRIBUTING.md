# Contributing to TIDNB

Thank you for contributing to **Things I Did Not Buy (TIDNB)**!

---

## 1. Code of Conduct

TIDNB is built with care, intentionality, and respect for user focus. We value code simplicity, mathematical precision, and high performance.

---

## 2. Getting Started

1. **Clone the repository:**
   ```bash
   git clone <repo-url>
   cd tidnb
   ```
2. **Switch to `develop` branch:**
   ```bash
   git checkout develop
   ```
3. **Install dependencies:**
   ```bash
   flutter pub get
   ```
4. **Configure Git hooks (recommended):**
   ```bash
   ./scripts/setup_hooks.sh
   ```
   *Installs native pre-commit, commit-msg, and pre-push hooks without Node.js/Husky.*
5. **Run the test suite:**
   ```bash
   flutter test
   ```
6. **Run the linter:**
   ```bash
   flutter analyze
   ```

---

## 3. Native Git Hooks

TIDNB uses zero-dependency native git hooks located in `.githooks/`:
- **`pre-commit`**: Automatically checks `dart format` and runs `flutter analyze`.
- **`commit-msg`**: Enforces Conventional Commits naming.
- **`pre-push`**: Runs `./scripts/verify_sanity.sh` (unit tests + coverage threshold check).

Activate hooks with:
```bash
./scripts/setup_hooks.sh
```

---

## 4. Pull Request Guidelines

Before opening a pull request:
1. Ensure your branch is named following conventions:
   - `feat/<feature-name>`
   - `fix/<bug-name>`
   - `refactor/<refactor-name>`
   - `docs/<doc-name>`
2. All new domain rules or state logic must include unit tests.
3. Code formatting must follow `dart format .`.
4. Ensure zero warnings in `flutter analyze`.
5. Test coverage must not degrade.
6. Submit PR targeting `develop`.

---

## 5. Conventional Commits

We follow Conventional Commits:
- `feat:` Introduces a new feature
- `fix:` Patches a bug
- `test:` Adds or fixes unit/widget tests
- `docs:` Updates documentation
- `refactor:` Code restructuring without functional changes
- `chore:` Tooling, CI, or dependency updates
