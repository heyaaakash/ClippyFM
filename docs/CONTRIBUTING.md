# Documentation contribution guidelines

To keep documentation maintainable and avoid duplication, please follow these rules when updating docs in this repository:

- Canonical documents (single source of truth):
  - `docs/FUNCTIONALITY.md` — master product & technical reference
  - `docs/KEYBOARD_SHORTCUTS.md` — user shortcuts quick reference
  - `docs/PREFERENCES_UI_GUIDE.md` — preferences UI and layout guide
  - `docs/GETTING_STARTED.md` — short user onboarding guide

- If your change affects user-facing behavior or settings, update `FUNCTIONALITY.md` and `GETTING_STARTED.md` as appropriate.
- Avoid adding new top-level docs files that duplicate content already in the canonical docs. If you need a long-form doc, add it under `docs/archived/` or open an issue to discuss adding a new canonical doc.
- When changing docs, update `docs/README.md` with a one-line summary so reviewers can quickly find the intent of the change.
- The repository includes a CI check that enforces the canonical docs policy (`.github/workflows/docs-check.yml`). If your PR triggers the check, follow the guidance in the check output.

If you want to propose a new canonical doc (for example, a full Developer Handbook), open an issue describing the scope and link to the proposed file name. Maintainership will review and approve before adding it to the canonical list.

Thanks — keeping docs small and focused helps everyone contribute.
