# Step 00 — Initialize

## Rules
- Detect if CLAUDE.md exists (update mode) or not (create mode)
- Discover ALL available documentation sources
- If updating, preserve user-added sections

## Process

1. **Parse flags** from `$ARGUMENTS`

2. **Check existing CLAUDE.md**:
   - If exists → read fully, identify sections, detect manual additions
   - Store as `{existing_content}` for merge later
   - Set `{has_existing}` = true/false

3. **Discover documentation sources**:
   - **Architecture**: `docs/architecture.md`, `docs/architecture/*.md`
   - **PRD**: `docs/prd.md`, `docs/prd/*.md`
   - **Stories/Epics**: `docs/stories/`, `docs/epics/`
   - **Config files**: `package.json`, `tsconfig.json`, `tailwind.config.*`, `.eslintrc*`, `Makefile`, `docker-compose.*`, etc.
   - **CI/CD**: `.github/workflows/`, `.gitlab-ci.yml`
   - **Existing README**: `README.md`

4. **Discover project setup**:
   - Package manager: npm / pnpm / yarn / bun (check lockfiles)
   - Language: TypeScript / JavaScript / Python / Go / Rust
   - Framework: Next.js / React / Vue / FastAPI / etc. (from dependencies)
   - Test runner: Jest / Vitest / pytest / etc.
   - Linter: ESLint / Biome / Ruff / etc.

5. **Present summary** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📋 CLAUDE.md Upsert initialized

   Mode: {Create | Update}
   {if update}Existing sections: {list}{/if}

   Sources found:
   - Architecture: ✓ / not found
   - PRD: ✓ / not found
   - Stories: {N} files / not found
   - Config files: {N} found

   Project detected:
   - Language: {lang}
   - Framework: {framework}
   - Package manager: {pm}
   - Test runner: {runner}

   [C] Continue to scan
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-scan.md`. Do not stop between this step and the next step.

## Next
Load `step-01-scan.md`
