# Plan review for #46 (Plan agent, spawned 2026-11-21T00:46Z, delivered after Phase 1)

Verdicts follow each finding: probed or folded into `task_plan.md` Phase 2.

- **B1** A pipe/markdown kable in an HTML knit carries no `chf-kable` class (test-chf_kable.R:404-407);
  stripping the override there leaves the caption at the table's inline 9 px. **Folded**: strip the
  override and add the paged class only where the kable carries `chf-kable`.
- **B2** A, B or C as default would wrap the 13-column table and break render tests. **Moot**: the
  owner kept 9 px table text.
- **G1** A `line_height` argument alone cannot keep caption tests green; tests through
  `chf_kable()` cannot pass arguments. **Folded**: one internal `chf_kable_type()` (line height,
  caption px, caption bold), mockable with `local_mocked_bindings`.
- **G2** Web caption question framing. **Settled by the owner**: web keeps kableExtra's 16 px; the
  override is removed in the paged PDF only.
- **G3** Do the removal after `kable_styling()`, outside `chf_kable_fit()`'s early return (`font =
  "1em"`), HTML only; a report piping into `kable_styling(font_size =)` puts the override back.
  **Folded** (document the second part).
- **G4** A report's own caption/td rule now overrides chef's, while the estimate reads chef's
  constants: state in `?chf_kable` limits. **Folded**.
- **O1** Offer a size of 9.75 px or less. **Done**: the owner's pick was 9 px.
- **O2/O3** Spell out answer-independent work; edit #45 only after the line-height decision.
  **Folded**.
- **A1** paged.js rewrites rules with `+` or `-of-type` (NthOfType, Following handlers) to 0,1,0
  specificity; chef's caption rule must use neither. **Folded** as a CSS comment. Probed claim of
  csstree Raw pass-through for `:where()`: proved end to end by the render test that asserts chef's
  size with no report rule.
- **A2** Line height inside `:where()` or not. **Decided**: cells' line height at normal specificity on
  the paged class (a report's body line-height no longer reaches tables, gate decision 1); the
  caption's size, weight and line height at zero specificity.
- **A3** Plan's "1.6 × pt" is stale. **Agreed** (findings); render tests use
  `pdftools::pdf_data(font_info = TRUE)` `font_size`/`font_name` (no poppler CLI), to be checked.
- **S1** chf_kable.js needs no change. **S2** note the probe's split marks read high. **Folded**.
- **AC1/AC2** tests: chef's size with no report rule; report rule wins; pipe caption; nested caption
  both pieces; LaTeX unchanged; web unchanged. **Folded**.
