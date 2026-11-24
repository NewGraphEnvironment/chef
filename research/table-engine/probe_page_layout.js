// A probe handler for chef#70 (#66, #38), appended by probe_page_layout.R to the book's copy of
// pagedown's hooks.js, which every paged book loads (a book with a plain knitr::kable() table
// loads no chef script). It records how paged.js lays the book's tables out across pages:
//
//   * every break paged.js makes (`onBreakToken`, after every `onOverflow` handler has run): the
//     page, the node the break starts at, and whether the overflow takes every body row of its
//     table on the page (no row stays before it);
//   * the overflow paged.js itself found, before any handler moved it (`onOverflow`);
//   * the height of each table's first body row on the page at each overflow check (`layout`),
//     kept when it changes, so a row that grows beside the rows laid out after it shows, with the
//     character budget the layout checks after (`maxChars`);
//   * the break rules paged.js recorded on the content (`afterParsed`): every element it gave a
//     `data-break-before`, `data-break-after` or `data-previous-break-after`, read from the
//     stylesheets' break properties;
//   * each row as printed (`afterRendered`), and errors the page raised.
//
// Results go to `window.chefProbe` as the layout runs, so a layout that never finishes still
// reports; `done` is set once paged.js has laid out every page. The log is capped (`cap` events of
// each kind, the rest counted), so a layout that loops does not fill the page's memory. The page
// number is the count of pages when the event fires, so a check paged.js repeats on an earlier
// page (its ResizeObserver) is logged under the last page.
(function () {
  if (typeof window === "undefined" || !window.Paged || !window.Paged.registerHandlers) return;
  const cap = 400;
  const probe = window.chefProbe = {
    done: false, errors: [], breaks: [], breaks_dropped: 0, found: [], found_dropped: 0,
    heights: [], heights_dropped: 0, checks: 0, pages: 0, printed: [], page_content: null, marks: [],
    user_agent: navigator.userAgent
  };
  window.addEventListener("error", e => probe.errors.push("error: " + (e.message || e)));
  window.addEventListener("unhandledrejection", e => probe.errors.push("rejection: " + e.reason));
  const keep = (list, dropped, x) => {
    if (list.length < cap) list.push(x); else probe[dropped] += 1;
  };

  const rowsOf = t => Array.from(t.querySelectorAll(":scope > tbody > tr"));
  const pageNow = () => document.querySelectorAll(".pagedjs_page").length;
  // The element a range starts at, as chef's handler reads it.
  const startOf = range => {
    const c = range.startContainer;
    const at = c.nodeType === Node.ELEMENT_NODE ? (c.childNodes[range.startOffset] || c) : c;
    return at.nodeType === Node.ELEMENT_NODE ? at : at.parentElement;
  };
  // What a node is, in words the R side can read: its tag, and its table and row where it has one.
  const say = el => {
    if (!el) return {tag: null};
    const node = el.nodeType === Node.ELEMENT_NODE ? el : el.parentElement;
    if (!node) return {tag: "#text"};
    const tr = node.closest("tr[data-chef-row]");
    const table = node.closest("table[data-chef-probe]");
    return {
      tag: node.tagName, cls: node.className || "", id: node.id || "",
      table: table ? Number(table.getAttribute("data-chef-probe")) : null,
      row: tr ? Number(tr.getAttribute("data-chef-row")) : null,
      text: (node.textContent || "").replace(/\s+/g, " ").trim().slice(0, 40)
    };
  };
  // The first body row of each tagged table on the page being laid out, with its height.
  const firstRows = rendered => Array.from(rendered.querySelectorAll("table[data-chef-probe]")).map(t => {
    const trs = rowsOf(t).filter(tr => tr.hasAttribute("data-chef-row"));
    const first = trs[0];
    return {
      table: Number(t.getAttribute("data-chef-probe")), rows: trs.length,
      first: first ? Number(first.getAttribute("data-chef-row")) : null,
      last: trs.length ? Number(trs[trs.length - 1].getAttribute("data-chef-row")) : null,
      first_px: first ? first.getBoundingClientRect().height : null,
      cells_last: trs.length ? trs[trs.length - 1].children.length : null,
      resumed: t.hasAttribute("data-split-from"), split_class: first ? first.classList.contains("chf-kable-split") : null
    };
  });

  let seen = "";
  window.Paged.registerHandlers(class extends window.Paged.Handler {
    beforeParsed(content) {
      // Tag the source, so the pages can be read back table by table and row by row. Every table
      // that holds body rows: a plain knitr::kable() table carries no chef class.
      Array.from(content.querySelectorAll("table")).filter(t => rowsOf(t).length).forEach((t, k) => {
        t.setAttribute("data-chef-probe", String(k + 1));
        rowsOf(t).forEach((tr, i) => tr.setAttribute("data-chef-row", String(i + 1)));
      });
    }

    // After paged.js's own handlers have read the stylesheets' break properties onto the content.
    afterParsed(parsed) {
      try {
        parsed.querySelectorAll("[data-break-before], [data-break-after], [data-previous-break-after]").forEach(el => {
          if (probe.marks.length >= 80) return;
          probe.marks.push(Object.assign(say(el), {
            before: el.dataset.breakBefore || null, after: el.dataset.breakAfter || null,
            previous_after: el.dataset.previousBreakAfter || null
          }));
        });
      } catch (e) {
        probe.errors.push("afterParsed: " + e);
      }
    }

    // Called before each overflow check.
    layout(rendered, layout) {
      try {
        probe.checks += 1;
        const rows = firstRows(rendered);
        const key = JSON.stringify(rows.map(r => [r.table, r.first, r.last, r.cells_last, Math.round(r.first_px)]));
        if (key === seen) return;
        seen = key;
        const area = layout && layout.bounds ? layout.bounds.height : null;
        rows.forEach(r => keep(probe.heights, "heights_dropped",
          Object.assign({page: pageNow(), check: probe.checks, area_px: area,
            max_chars: layout ? layout.maxChars : null}, r)));
      } catch (e) {
        probe.errors.push("layout: " + e);
      }
    }

    // The overflow paged.js found, before any handler's answer.
    onOverflow(overflow, rendered) {
      try {
        if (!overflow) return undefined;
        keep(probe.found, "found_dropped", Object.assign({page: pageNow(), check: probe.checks}, say(startOf(overflow))));
      } catch (e) {
        probe.errors.push("onOverflow: " + e);
      }
      return undefined;
    }

    // The break paged.js makes, after every onOverflow handler.
    onBreakToken(breakToken, overflow, rendered, layout) {
      try {
        if (!breakToken || !breakToken.node) {
          keep(probe.breaks, "breaks_dropped", {page: pageNow(), check: probe.checks, tag: null});
          return undefined;
        }
        const at = say(breakToken.node);
        const el = overflow ? startOf(overflow) : null;
        const tr = el && el.closest("tr[data-chef-row]");
        const table = el && el.closest("table[data-chef-probe]");
        // No body row of the table on the page stays before the overflow: it takes them all.
        let every = null;
        if (table && rendered.contains(table)) {
          const trs = rowsOf(table).filter(x => x.hasAttribute("data-chef-row"));
          every = trs.length > 0 && !trs.some(x => overflow.comparePoint(x, 0) < 0);
        }
        keep(probe.breaks, "breaks_dropped", Object.assign({
          page: pageNow(), check: probe.checks, offset: breakToken.offset, every_row: every,
          row_px: tr ? tr.getBoundingClientRect().height : null,
          area_px: layout && layout.bounds ? layout.bounds.height : null,
          rows_on_page: table ? rowsOf(table).filter(x => x.hasAttribute("data-chef-row")).length : null
        }, at));
      } catch (e) {
        probe.errors.push("onBreakToken: " + e);
      }
      return undefined;
    }

    afterPageLayout() {
      probe.pages = pageNow();
    }

    afterRendered(pages) {
      try {
        const area = document.querySelector(".pagedjs_page .pagedjs_page_content");
        if (area) {
          const r = area.getBoundingClientRect();
          probe.page_content = {width_px: r.width, height_px: r.height};
        }
        probe.pages = pages.length;
        document.querySelectorAll(".pagedjs_page").forEach((pg, p) => {
          pg.querySelectorAll("table[data-chef-probe]").forEach(t => {
            const hidden = getComputedStyle(t).visibility === "hidden";
            t.querySelectorAll(":scope > tbody > tr[data-chef-row]").forEach(tr => {
              probe.printed.push({
                table: Number(t.getAttribute("data-chef-probe")),
                row: Number(tr.getAttribute("data-chef-row")), page: p + 1,
                row_px: tr.getBoundingClientRect().height, hidden: hidden,
                split: tr.hasAttribute("data-split-from") || tr.hasAttribute("data-split-to"),
                cls: tr.className
              });
            });
          });
        });
      } catch (e) {
        probe.errors.push("afterRendered: " + e);
      }
      probe.done = true;
    }
  });
})();
