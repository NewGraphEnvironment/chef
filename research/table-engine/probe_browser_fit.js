// A probe handler for chef#47, appended by probe_browser_fit.R to the book's copy of
// chf_kable.js (after chef's own handler, where an implementation would run from). It answers:
//
//   * Can a paged.js `beforeParsed` handler lay out a chf_kable() table offscreen, under the
//     document's stylesheets, and read the `@page` content box, before paged.js cuts anything
//     into pages? (`measure`)
//   * Does a warning from such a handler reach R through pagedown::chrome_print()? (`mode`)
//   * Does a class set in `beforeParsed` survive into the chunked layout? (`mark`)
//
// Configured by `window.chefProbeConfig`, which probe_browser_fit.R writes above this file:
//   {mode: "measure" | "none" | "console" | "throw" | "defer" | "defer_after" | "reject",
//    mark: null | {table: <1-based>, row: <1-based body row>}}
// Results go to `window.chefProbe`, with `done` set once paged.js has laid out every page.
(function () {
  if (typeof window === "undefined" || !window.Paged || !window.Paged.registerHandlers) return;
  const cfg = Object.assign({mode: "measure", mark: null}, window.chefProbeConfig || {});
  const probe = window.chefProbe = {
    done: false, mode: cfg.mode, errors: [], tables: [], page: null, printed: [],
    user_agent: navigator.userAgent, before_parsed_ms: null
  };

  const rowsOf = t => Array.from(t.querySelectorAll(":scope > tbody > tr"));
  const captionOf = t => {
    const c = t.querySelector(":scope > caption");
    return c ? c.textContent.replace(/\s+/g, " ").trim() : "";
  };
  const message = (k, cap, hook) => `chef probe: table ${k} ("${cap}") from ${hook}`;

  // A hidden box in the document's body, which in beforeParsed holds only paged.js's template:
  // what is laid out in it is styled by the document's stylesheets as paged.js has rewritten them.
  const offscreen = (width, cls) => {
    const d = document.createElement("div");
    if (cls) d.className = cls;
    d.style.cssText = `position: absolute; left: -100000px; top: 0; visibility: hidden; width: ${width};`;
    document.body.appendChild(d);
    return d;
  };
  // A length in px from a custom property, resolved where paged.js's rules for a page apply.
  const lengthOf = (host, prop) => {
    const d = document.createElement("div");
    d.style.cssText = `position: absolute; width: var(${prop});`;
    host.appendChild(d);
    const w = d.getBoundingClientRect().width;
    d.remove();
    return w;
  };

  // The `@page` content box, from the variables paged.js writes from the document's @page rule:
  // the page box from :root, and the margins on a right-hand page.
  const pageBox = () => {
    const host = offscreen("auto", "pagedjs_page pagedjs_right_page");
    const root = getComputedStyle(document.documentElement);
    const page = getComputedStyle(host);
    const raw = {};
    for (const p of ["--pagedjs-pagebox-width", "--pagedjs-pagebox-height", "--pagedjs-margin-top",
      "--pagedjs-margin-right", "--pagedjs-margin-bottom", "--pagedjs-margin-left"]) {
      raw[p] = (page.getPropertyValue(p) || root.getPropertyValue(p)).trim();
    }
    const v = {};
    for (const p of Object.keys(raw)) v[p] = lengthOf(host, p);
    host.remove();
    return {
      raw: raw,
      width_px: v["--pagedjs-pagebox-width"] - v["--pagedjs-margin-left"] - v["--pagedjs-margin-right"],
      height_px: v["--pagedjs-pagebox-height"] - v["--pagedjs-margin-top"] - v["--pagedjs-margin-bottom"]
    };
  };

  // A copy of `table` holding its header and the body rows `trs` (and its caption if `caption`).
  const partOf = (table, trs, caption) => {
    const c = table.cloneNode(false);
    const cap = table.querySelector(":scope > caption");
    if (caption && cap) c.appendChild(cap.cloneNode(true));
    const head = table.querySelector(":scope > thead");
    if (head) c.appendChild(head.cloneNode(true));
    const body = document.createElement("tbody");
    for (const tr of trs) body.appendChild(tr.cloneNode(true));
    c.appendChild(body);
    return c;
  };

  // Each chf_kable() table laid out offscreen, as chef's R estimate models it.
  const measure = (table, k, textWidth) => {
    const rows = rowsOf(table);
    const out = {table: k, caption: captionOf(table), classes: table.className, rows: []};
    // The narrowest the whole table can be laid out: in a 1 px box a table shrinks to its
    // min-content width. chef's `table` estimate leaves out the caption and the wrap rule.
    let box = offscreen("1px");
    let c = table.cloneNode(true);
    c.classList.remove("chf-kable-wrap");
    const cap = c.querySelector(":scope > caption");
    if (cap) cap.remove();
    box.appendChild(c);
    out.min_table_px = c.getBoundingClientRect().width;
    box.remove();
    // The header with each body row alone: in a 1 px box, its narrowest (chef's `page` is the
    // widest of these); in a box the text block's width, its height and the header's, with the
    // classes chef wrote: the layout chef's R estimate models (not measured against the pages).
    rows.forEach((tr, i) => {
      const narrow = offscreen("1px");
      const n = partOf(table, [tr], false);
      n.classList.remove("chf-kable-wrap");
      narrow.appendChild(n);
      const min_px = n.getBoundingClientRect().width;
      narrow.remove();
      const wide = offscreen(`${textWidth}px`);
      const w = partOf(table, [tr], false);
      wide.appendChild(w);
      const r = w.querySelector(":scope > tbody > tr");
      const h = w.querySelector(":scope > thead > tr:last-child");
      const head = w.querySelector(":scope > thead");
      out.rows.push({
        row: i + 1, cls: tr.className, min_px: min_px, row_px: r.getBoundingClientRect().height,
        head_px: head ? head.getBoundingClientRect().height : 0,
        head_row_px: h ? h.getBoundingClientRect().height : 0,
        table_px: w.getBoundingClientRect().width
      });
      wide.remove();
    });
    // The caption beside the first row, at the text block's width.
    box = offscreen(`${textWidth}px`);
    c = partOf(table, rows.slice(0, 1), true);
    box.appendChild(c);
    const capEl = c.querySelector(":scope > caption");
    out.caption_px = capEl ? capEl.getBoundingClientRect().height : 0;
    // What reached the cells: the document's font and line height, or the browser's defaults.
    const td = c.querySelector(":scope > tbody td");
    if (td) {
      const cs = getComputedStyle(td);
      out.cell = {font_family: cs.fontFamily, font_size: cs.fontSize, line_height: cs.lineHeight,
        pad_top: cs.paddingTop, pad_left: cs.paddingLeft,
        border_spacing: getComputedStyle(c).borderSpacing};
    }
    box.remove();
    return out;
  };

  window.Paged.registerHandlers(class extends window.Paged.Handler {
    beforeParsed(content) {
      const t0 = performance.now();
      const tables = Array.from(content.querySelectorAll("table.chf-kable"));
      // Tag the source, so the laid-out pages can be read back table by table and row by row.
      tables.forEach((t, k) => {
        t.setAttribute("data-chef-probe", String(k + 1));
        rowsOf(t).forEach((tr, i) => tr.setAttribute("data-chef-row", String(i + 1)));
      });
      if (cfg.mark) {
        const t = tables[cfg.mark.table - 1];
        const tr = t && rowsOf(t)[cfg.mark.row - 1];
        if (tr) tr.classList.add("chf-kable-split");
        else probe.errors.push("mark: no such row");
      }
      try {
        probe.page = pageBox();
        if (cfg.mode === "measure") {
          tables.forEach((t, k) => probe.tables.push(measure(t, k + 1, probe.page.width_px)));
        }
      } catch (e) {
        probe.errors.push(String(e && e.stack || e));
      }
      probe.before_parsed_ms = performance.now() - t0;
      const caps = tables.map(captionOf);
      if (cfg.mode === "console") caps.forEach((c, k) => console.warn(message(k + 1, c, "console.warn in beforeParsed")));
      if (cfg.mode === "throw") throw new Error(message(1, caps[0], "a throw in beforeParsed"));
      if (cfg.mode === "defer") {
        caps.forEach((c, k) => setTimeout(() => { throw new Error(message(k + 1, c, "a setTimeout set in beforeParsed")); }, 0));
      }
      if (cfg.mode === "reject") {
        caps.forEach((c, k) => { Promise.reject(new Error(message(k + 1, c, "a rejected promise in beforeParsed"))); });
      }
    }

    afterRendered(pages) {
      try {
        const area = document.querySelector(".pagedjs_page .pagedjs_page_content");
        if (area) {
          const r = area.getBoundingClientRect();
          probe.page_content = {width_px: r.width, height_px: r.height};
        }
        probe.pages = pages.length;
        // Each row as printed: its page, its height, and whether paged.js split it.
        document.querySelectorAll(".pagedjs_page").forEach((pg, p) => {
          pg.querySelectorAll("table[data-chef-probe]").forEach(t => {
            const tw = t.getBoundingClientRect().width;
            t.querySelectorAll(":scope > tbody > tr[data-chef-row]").forEach(tr => {
              probe.printed.push({
                table: Number(t.getAttribute("data-chef-probe")),
                row: Number(tr.getAttribute("data-chef-row")), page: p + 1,
                row_px: tr.getBoundingClientRect().height, table_px: tw,
                split: tr.hasAttribute("data-split-from") || tr.hasAttribute("data-split-to"),
                cls: tr.className
              });
            });
          });
        });
      } catch (e) {
        probe.errors.push(String(e && e.stack || e));
      }
      if (cfg.mode === "defer_after") {
        const caps = Array.from(document.querySelectorAll(".pagedjs_page table[data-chef-probe]:not([data-split-from]) > caption"))
          .map(c => c.textContent.replace(/\s+/g, " ").trim());
        caps.forEach((c, k) => setTimeout(() => { throw new Error(message(k + 1, c, "a setTimeout set in afterRendered")); }, 0));
      }
      probe.done = true;
    }
  });
})();
