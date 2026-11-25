// chef: in the paged PDF, two paged.js handlers for chf_kable() tables. First, before paged.js lays
// out any page, each table is measured in the browser and marked too wide or its rows too tall where
// chf_kable()'s estimate in R missed it (chef#48; "The browser's fit" below). Once paged.js has read
// the stylesheets' break rules onto the content, a `break-after: avoid` it put on the element after
// a table, by skipping the table, is taken off (chef#38; "Skipped by paged.js" below; a forced
// break put there the same way is left). Second, while paged.js
// finds where a page overflows: a table
// whose first row does not fit below its caption and
// header moves whole to the next page, caption included (chef#34, research/table-pdf-page-breaks.md in the
// source repository). Rows are kept whole (chf_kable.css), so such a row would move to the next
// page alone, and pagedown's RepeatingTableHeadersHandler hides the part left behind, which holds
// only the caption and header. This handler runs when paged.js finds where the page overflows: if
// the overflow takes every body row of the table on the page, it starts the overflow before the
// table instead, so paged.js cuts the whole table from the page before any other handler reads
// the page (the table of contents, running heads and page references then name the page the table
// prints on). It moves, with the table, a heading kept with it by `break-after: avoid` and the
// section that heading opens; where those headings open the page, they stay and the table moves
// alone (chef#38). The handler does nothing outside paged.js (the web book, Shiny), where `Paged`
// is undefined, and it moves no table:
//   * when the table is the first thing on its page: the next page would start where this one did,
//     and paged.js would then end the layout, dropping the rest;
//   * for a table resumed from an earlier page;
//   * when a body row, or the start of one, stays on the page, which keeps the caption.
// Where no table moves, and the table is the first thing on its page (as one resumed from an
// earlier page is), a first row that fits there only without the rows laid out after it keeps the
// page to itself (chef#66; "A row and its page-mates" below).
(function () {
  if (typeof window === "undefined" || !window.Paged || !window.Paged.registerHandlers) return;

  const rows = table => Array.from(table.querySelectorAll(":scope > tbody > tr"));

  // Whether anything that prints sits in `area` before `el`: text, or an image or the like.
  const contentBefore = (area, el) => {
    const walker = document.createTreeWalker(area, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    for (let n = walker.nextNode(); n; n = walker.nextNode()) {
      if (n === el || el.contains(n)) return false;
      if (!(el.compareDocumentPosition(n) & Node.DOCUMENT_POSITION_PRECEDING)) return false;
      if (n.contains(el)) continue;
      if (n.nodeType === Node.TEXT_NODE ? n.textContent.trim().length > 0 :
        n.matches("img, svg, canvas, video, iframe, object, embed")) return true;
    }
    return false;
  };

  // The chf_kable() table on the page that the overflow starts in, or at.
  const tableAt = (overflow, rendered) => {
    const c = overflow.startContainer;
    const at = c.nodeType === Node.ELEMENT_NODE ? (c.childNodes[overflow.startOffset] || c) : c;
    const el = at.nodeType === Node.ELEMENT_NODE ? at : at.parentElement;
    const table = el && el.closest("table.chf-kable");
    return table && rendered.contains(table) ? table : null;
  };

  // ---------------------------------------------------------------------------------------------
  // A row and its page-mates (chef#66). A row shares its columns with the rows on its page, and
  // paged.js 0.1.43 lays rows out after it before it looks for overflow (it checks only after a
  // budget of characters, then at every node). A later row's long word in another column can so
  // narrow the row's own column that the row, which fits its page alone, no longer does. Kept
  // whole, it leaves the page with its tbody, and paged.js breaks at that tbody. On a table
  // resumed from an earlier page that break is the source tbody's start, the table's first row
  // again, so the layout loops between two breaks until the print times out. On a table that is
  // the first thing on its page, the page is left with a caption and header pagedown hides, the
  // next page meets the same overflow, its break is the one it began at, and paged.js ends the
  // layout there.
  //
  // This step acts only in those two places, where paged.js's own break is known to fail: the
  // overflow takes every body row of the table on the page, and nothing at all stands before the
  // table on that page, as is so of every table resumed from an earlier one. Anywhere else the table moves
  // whole, by `moved()` or by paged.js's own break, as it did, and meets this step at the top of
  // the next page if its first row is still crowded there. The step does not ask why the first
  // row is off the page (a reason read from the row's box was wrong twice: code-check rounds 2
  // and 3). It asks what would print: with the rows after the first hidden, does the first lie in
  // the page's column, by paged.js's own test for an element (findOverflow())? If so the overflow
  // starts after that row: it keeps the page, whole, and the rows after it start the next. Nothing
  // is marked and nothing warns, since nothing breaks.
  //
  // "Nothing at all" is the page's own content read node by node, not `contentBefore()`'s scan
  // for text: `moved()` declines behind a box that holds no text, where paged.js's own break
  // still moves a table whole, and this step, run on that decline alone, cut a table a report
  // keeps whole after its first row (code-check round 4). One case is left as it prints: a report
  // that keeps a tbody whole (`break-inside: avoid`) on a table longer than a page gets one row
  // to a page until the rest fits, where the print used to end at the table with rows lost.
  const opensPage = (rendered, el) => {
    for (let n = el; n && n !== rendered; n = n.parentNode) {
      for (let p = n.previousSibling; p; p = p.previousSibling) {
        if (p.nodeType === Node.ELEMENT_NODE) return false;
        if (p.nodeType === Node.TEXT_NODE && p.textContent.trim().length > 0) return false;
      }
    }
    return true;
  };
  const kept = (overflow, rendered, bounds) => {
    if (!overflow || !rendered || !bounds) return undefined;
    const table = tableAt(overflow, rendered);
    if (!table) return undefined;
    if (!opensPage(rendered, table)) return undefined;
    const trs = rows(table);
    if (trs.length < 2 || trs.some(tr => overflow.comparePoint(tr, 0) < 0)) return undefined;
    const end = Math.round(bounds.right);
    const fits = () => {
      const r = trs[0].getBoundingClientRect();
      return r.height > 0 && Math.round(r.left) < end && Math.floor(r.right) <= end;
    };
    if (fits()) return undefined;
    const rest = trs.slice(1);
    const was = rest.map(tr => tr.style.display);
    let alone = false;
    try {
      rest.forEach(tr => {
        tr.style.display = "none";
      });
      alone = fits();
    } finally {
      rest.forEach((tr, i) => {
        tr.style.display = was[i];
      });
    }
    if (!alone) return undefined;
    const range = overflow.cloneRange();
    range.setStartBefore(trs[1]);
    return range;
  };

  // The overflow, started before the table (and what moves with it) when it would take every
  // body row of a chf_kable() table off the page; otherwise undefined, which leaves it as it is.
  const moved = (overflow, rendered) => {
    if (!overflow || !rendered) return undefined;
    const table = tableAt(overflow, rendered);
    if (!table || table.hasAttribute("data-split-from")) return undefined;
    // A row before the overflow's start, whole or begun, stays on the page with the caption.
    if (rows(table).some(tr => overflow.comparePoint(tr, 0) < 0)) return undefined;
    // The first element to move: a heading or other element right before the table with
    // `break-after: avoid`, which paged.js records on that element as data-break-after (not on the
    // table, which it marks undisplayed); only what is on this page. What moves is also the first
    // content of its parent (a heading opening its section): move the parent too, or an empty copy
    // of it stays on the page, and with it the id bookdown gives a section, which the table of
    // contents and page references resolve. Not a parent begun on an earlier page, nor past the
    // page's own container. The two steps alternate, so a section's heading moves with a
    // subsection that opens straight below it.
    let start = table;
    for (let i = 0; i < 12; i++) {
      const p = start.previousElementSibling;
      if (p && p.dataset.breakAfter === "avoid") {
        start = p;
        continue;
      }
      const up = start.parentElement;
      if (up && up !== rendered && rendered.contains(up) && !up.hasAttribute("data-split-from") &&
        !contentBefore(up, start)) {
        start = up;
        continue;
      }
      break;
    }
    // Something must print before what moves: otherwise the next page would start where this one
    // did, and paged.js then ends the whole layout, dropping everything after it. Where the
    // headings that would move with the table open the page, they stay and the table moves alone:
    // left there, its caption would be hidden with the part that holds no row (chef#38).
    if (!contentBefore(rendered, start)) {
      if (start === table || !contentBefore(rendered, table)) return undefined;
      start = table;
    }
    const range = overflow.cloneRange();
    range.setStartBefore(start);
    return range;
  };

  // ---------------------------------------------------------------------------------------------
  // The browser's fit (chef#48). chf_kable() marks, at knit time, a table too wide for the text
  // block (chf-kable-wrap, with a floor under each cell) and a row too tall for a page
  // (chf-kable-split), from an estimate in R: Helvetica's widths, chef's line height and padding,
  // and chef's options for the text block. Under another font, a report rule on the cells or
  // another page the estimate can miss, and a header too wide or a row too tall kept whole hangs
  // the print or ends the PDF at that table (chef#40). Before paged.js lays out any page, this lays
  // each chf_kable() table out in the browser, under the document's own stylesheets and fonts,
  // against the `@page` text block, and adds what the estimate left out, with a warning naming the
  // table. It never removes a class R set; where R's floors still do not fit, it narrows them.
  // What it measures is what chf_kable() estimates (research/table-pdf-sizing.md in the source
  // repository): the header with each body row at its narrowest, since paged.js lays a long table
  // out a page at a time; then, after any wrap, the header with each row at the text block's width,
  // the first row with its caption. A row prints beside the other rows on its page, where it can
  // come out taller than alone, so a row within three lines of the page's height is marked too, as R
  // marks it. A failure leaves the table as R wrote it.
  //
  // Not seen, so not allowed for: rules paged.js has set aside while it reads the stylesheets
  // (selectors with `+` or `-of-type`, and rules for page boxes), a rule on an ancestor's id, and a
  // rule on the table's place among its siblings (`:first-child`).

  // The body rows R counts and marks too tall (chf_mark_rows()): those of the first tbody.
  const bodyRows = table => {
    const b = table.querySelector(":scope > tbody");
    return b ? Array.from(b.querySelectorAll(":scope > tr")) : [];
  };
  // The body rows R measures for the width and floors (chf_kable_cells(), chf_style_cells()): those
  // of every tbody, as an escape = FALSE cell can make a second one.
  const everyRow = table => Array.from(table.querySelectorAll(":scope > tbody > tr"));
  const cellsOf = tr => Array.from(tr.children).filter(c => c.tagName === "TH" || c.tagName === "TD");
  const headRows = table => Array.from(table.querySelectorAll(":scope > thead > tr"));

  // A caption in several pieces makes kable() write the table that holds the rows inside others, one
  // per piece; the browser lifts them out before it, each holding a caption and no rows.
  const piecesBefore = table => {
    const out = [];
    for (let p = table.previousElementSibling; p && p.matches("table.chf-kable") &&
      !p.querySelector(":scope > thead, :scope > tbody"); p = p.previousElementSibling) {
      out.unshift(p);
    }
    return out;
  };
  const nameOf = table => {
    const text = [...piecesBefore(table), table].map(t => {
      const c = t.querySelector(":scope > caption");
      return c ? c.textContent : "";
    }).join(" ").replace(/\s+/g, " ").trim();
    return text ? "\"" + text + "\"" : "a table";
  };

  // A hidden box in the document's body: in beforeParsed the body holds only paged.js's template, and
  // what is laid out in it is styled by the document's stylesheets as paged.js has rewritten them.
  const offscreen = width => {
    const d = document.createElement("div");
    d.style.cssText = "position: absolute; left: -100000px; top: 0; visibility: hidden; width: " +
      width + ";";
    document.body.appendChild(d);
    return d;
  };

  // The names of the named pages the stylesheets define, from the rules paged.js writes for them.
  const namedPages = () => {
    const names = new Set();
    for (const sheet of Array.from(document.styleSheets)) {
      let rules;
      try {
        rules = sheet.cssRules;
      } catch (e) {
        continue;
      }
      for (const r of Array.from(rules || [])) {
        const m = (r.selectorText || "").match(/\.pagedjs_named_page\.pagedjs_([A-Za-z0-9_-]+?)_page\b/g);
        (m || []).forEach(x => names.add(x.replace(/^\.pagedjs_named_page\.pagedjs_/, "").replace(/_page$/, "")));
      }
    }
    return Array.from(names);
  };

  // The text block in px: the page box less its margins and padding, from the variables paged.js
  // writes from the document's @page rules, read where its rules for a first, a left and a
  // right page apply, and for each named page; the smallest width and height of them.
  const textBlock = () => {
    const root = getComputedStyle(document.documentElement);
    const sides = ["top", "right", "bottom", "left"];
    const props = ["--pagedjs-pagebox-width", "--pagedjs-pagebox-height"];
    // Not the border: paged.js 0.1.43 writes an @page border into --pagedjs-border-*, but the page
    // content it lays out is as wide with a 20 px border as without one, and 40 px narrower with a
    // 20 px padding (code-check round 1, measured 2026-11-23).
    for (const s of sides) props.push("--pagedjs-margin-" + s, "--pagedjs-padding-" + s);
    const kinds = ["pagedjs_right_page", "pagedjs_left_page", "pagedjs_first_page pagedjs_right_page"];
    for (const n of namedPages()) {
      const named = "pagedjs_named_page pagedjs_" + n + "_page ";
      kinds.push(named + "pagedjs_right_page", named + "pagedjs_left_page",
        named + "pagedjs_" + n + "_first_page pagedjs_right_page");
    }
    const out = {width: Infinity, height: Infinity};
    for (const cls of kinds) {
      const host = offscreen("auto");
      host.className = "pagedjs_page " + cls;
      try {
        const page = getComputedStyle(host);
        const v = {};
        for (const p of props) {
          const raw = (page.getPropertyValue(p) || root.getPropertyValue(p)).trim();
          if (!raw) {
            if (p.indexOf("--pagedjs-pagebox-") === 0 || p.indexOf("--pagedjs-margin-") === 0) {
              throw new Error("no " + p + " from paged.js");
            }
            v[p] = 0;
            continue;
          }
          const d = document.createElement("div");
          d.style.cssText = "position: absolute; width: var(" + p + ");";
          host.appendChild(d);
          v[p] = d.getBoundingClientRect().width;
          d.remove();
        }
        const less = (a, b) => v["--pagedjs-margin-" + a] + v["--pagedjs-padding-" + a] +
          v["--pagedjs-margin-" + b] + v["--pagedjs-padding-" + b];
        out.width = Math.min(out.width, v["--pagedjs-pagebox-width"] - less("left", "right"));
        out.height = Math.min(out.height, v["--pagedjs-pagebox-height"] - less("top", "bottom"));
      } finally {
        host.remove();
      }
    }
    if (!(out.width > 0 && out.height > 0 && isFinite(out.width) && isFinite(out.height))) {
      throw new Error("no text block from paged.js");
    }
    return out;
  };

  // Copies of `table`'s ancestors in the content, every attribute but the id (so a report rule on
  // `.section table`, an inline font size or a `lang` still applies), nested in `box`; the innermost
  // is returned.
  const ancestorsIn = (table, box) => {
    const chain = [];
    for (let a = table.parentElement; a; a = a.parentElement) chain.unshift(a);
    let at = box;
    for (const a of chain) {
      const c = a.cloneNode(false);
      c.removeAttribute("id");
      at.appendChild(c);
      at = c;
    }
    return at;
  };

  // Lay out `parts` (elements) one under the other in a box `width` wide, straight inside copies of
  // the table's ancestors (so `.section > table` reaches them; a rule on the table's position among
  // its siblings, such as `:first-child`, may not), all at once, and return `read` of each and the
  // width the innermost copy leaves for them.
  const layOut = (table, width, parts, read) => {
    const box = offscreen(width);
    try {
      const at = ancestorsIn(table, box);
      for (const p of parts) at.appendChild(p);
      // The parent's content width: its client width (inside its borders) less its padding.
      const cs = getComputedStyle(at);
      return {values: parts.map(read), room: at.clientWidth - (parseFloat(cs.paddingLeft) || 0) -
        (parseFloat(cs.paddingRight) || 0)};
    } finally {
      box.remove();
    }
  };

  // The cells chf_kable() floors (chf_kable_fit()): every header cell, and each body cell with no
  // min-width of its own, a col_width_min's. In a table R wrapped, R writes the floor it gave in
  // px on the table tag (data-chf-floor), and a body cell holding that min-width holds R's floor, not
  // a col_width_min of its own; read from the tag, since a table with no header, or one given another
  // header row after chf_kable() returned, has no header cell R floored. `table` is the table or a
  // copy of it.
  const floorCells = table => {
    const out = [];
    headRows(table).forEach(tr => out.push(...cellsOf(tr)));
    const rFloor = parseFloat(table.getAttribute("data-chf-floor"));
    everyRow(table).forEach(tr => cellsOf(tr).forEach(td => {
      const own = td.style.minWidth;
      const isR = !isNaN(rFloor) && /px$/.test(own) && Math.abs(parseFloat(own) - rFloor) < 0.006;
      if (!own || td.dataset.chefFloor !== undefined || isR) out.push(td);
    }));
    return out;
  };
  const setFloor = (table, floor) => floorCells(table).forEach(td => {
    td.style.minWidth = floor + "px";
    td.dataset.chefFloor = "";
  });

  // A copy of `table` with its header and the body rows `trs` (rows of `table`), its caption with
  // `caption`, the wrap class with `wrap`, and the floor `floor` (px) with a number.
  const partOf = (table, trs, caption, wrap, floor) => {
    const c = table.cloneNode(false);
    c.removeAttribute("id");
    if (wrap) c.classList.add("chf-kable-wrap");
    const cap = table.querySelector(":scope > caption");
    if (caption && cap) c.appendChild(cap.cloneNode(true));
    const head = table.querySelector(":scope > thead");
    if (head) c.appendChild(head.cloneNode(true));
    const body = document.createElement("tbody");
    for (const tr of trs) body.appendChild(tr.cloneNode(true));
    c.appendChild(body);
    if (typeof floor === "number") setFloor(c, floor);
    return c;
  };

  // The height of a laid-out copy with its caption, which a table's own box can leave out.
  const tall = t => {
    const r = t.getBoundingClientRect();
    const cap = t.querySelector(":scope > caption");
    if (!cap) return r.height;
    const c = cap.getBoundingClientRect();
    return Math.max(r.bottom, c.bottom) - Math.min(r.top, c.top);
  };

  // The widest the header with any one body row of any tbody (the header alone, with none) can be
  // laid out, plus the table's own side margins (`margins`): it has to fit its parent's content width
  // (`room`) margins and all (code-check round 4: a report's margin on the table printed past the
  // margin, or hung the print).
  const widest = (table, wrap, floor, margins) => {
    const all = everyRow(table);
    const groups = all.length ? all.map(tr => [tr]) : [[]];
    const narrow = layOut(table, "1px", groups.map(g => partOf(table, g, false, wrap, floor)),
      t => t.getBoundingClientRect().width).values;
    return Math.max.apply(null, narrow) + margins;
  };

  // The table's own left and right margins together. Read from a copy in a box as wide as its content,
  // where auto margins are 0 and set ones are kept, so the box's content width is the table's margin
  // box; in the 1 px box an overflowing table's right margin goes negative, and its computed margins
  // cancel its width.
  const sideMargins = table => {
    const r = layOut(table, "max-content", [partOf(table, everyRow(table).slice(0, 1), false, false, null)],
      t => t.getBoundingClientRect().width);
    return Math.max(0, r.room - r.values[0]);
  };

  // What the browser finds for one table, measured on copies; nothing is changed.
  const fitOf = (table, block) => {
    const rows = bodyRows(table);
    const n = rows.length;
    if (!n && !table.querySelector(":scope > thead")) return null;
    const room = layOut(table, block.width + "px", [], () => 0).room;
    const wrapped = table.classList.contains("chf-kable-wrap");
    const out = {wrap: false, floor: null, need: 0, tall: [], room: room};
    const margins = sideMargins(table);
    out.need = widest(table, false, null, margins);
    if (out.need > room + 0.5) {
      // A floor of 2.5 em of the cells' type (#50), narrowed until the header and widest row fit,
      // to 0 at least. A table R wrapped keeps R's floor where it fits.
      const fits = f => widest(table, true, f, margins) <= room + 0.5;
      if (!wrapped || !fits(undefined)) {
        const em = layOut(table, "auto", [partOf(table, everyRow(table).slice(0, 1), false, true, null)],
          t => parseFloat(getComputedStyle(t.querySelector("td, th") || t).fontSize) || 0).values[0];
        let f = Math.floor(2.5 * em * 100) / 100;
        if (!fits(f)) {
          let lo = 0;
          let hi = f;
          if (fits(lo)) {
            for (let i = 0; i < 12; i++) {
              const mid = (lo + hi) / 2;
              if (fits(mid)) lo = mid; else hi = mid;
            }
          }
          f = Math.floor(lo * 100) / 100;
        }
        out.wrap = !wrapped;
        out.floor = f;
      }
    }
    if (!n) return out;
    const wrap = wrapped || out.wrap;
    const floor = out.floor === null ? undefined : out.floor;
    // The line height the cells print at, for the margin; 1.2 em where it reads `normal`.
    const line = layOut(table, block.width + "px", [partOf(table, rows.slice(0, 1), false, wrap, floor)], t => {
      const cs = getComputedStyle(t.querySelector(":scope > tbody > tr > *") || t);
      const lh = parseFloat(cs.lineHeight);
      return isNaN(lh) ? 1.2 * (parseFloat(cs.fontSize) || 0) : lh;
    }).values[0];
    // The caption pieces lifted out before the table print above row 1 on its page.
    const pieces = piecesBefore(table).map(p => p.cloneNode(true));
    const parts = rows.map((tr, i) => partOf(table, [tr], i === 0, wrap, floor));
    // Each copy's height and top margin: the caption pieces and row 1 start the table on its page, top
    // margin and all; a row on a page of its own continues the table, with none.
    const got = layOut(table, block.width + "px", pieces.concat(parts),
      t => [tall(t), parseFloat(getComputedStyle(t).marginTop) || 0]).values;
    const above = got.slice(0, pieces.length).reduce((a, b) => a + b[0] + b[1], 0);
    got.slice(pieces.length).map((b, i) => b[0] + (i === 0 ? b[1] : 0)).forEach((h, i) => {
      if (h + (i === 0 ? above : 0) > block.height - 3 * line && !rows[i].classList.contains("chf-kable-split")) {
        out.tall.push(i + 1);
      }
    });
    return out;
  };

  // `msg` raised in R: thrown outside paged.js's call, so the page does not catch it, chrome_print()
  // raises it in R as a warning, and paged.js goes on; thrown inside the hook, it stops paged.js and
  // the print waits until its timeout (#47). console.warn() never reaches R.
  const toR = msg => setTimeout(() => {
    throw new Error(msg);
  }, 0);

  // The marks of `fit` put on the source table, and the warning that names it.
  const apply = (table, fit, block) => {
    const said = [];
    if (fit.floor !== null) {
      if (fit.wrap) table.classList.add("chf-kable-wrap");
      setFloor(table, fit.floor);
      said.push("needs at least " + Math.ceil(fit.need) + " px for its header and widest row, wider " +
        "than the " + Math.round(fit.room) + " px text block, so any word in it may break mid-word to " +
        "fit. Fewer columns or smaller type let it fit.");
    }
    if (fit.tall.length) {
      const rows = bodyRows(table);
      fit.tall.forEach(i => rows[i - 1].classList.add("chf-kable-split"));
      const n = fit.tall.length;
      const shown = n > 10 ? fit.tall.slice(0, 10).join(", ") + " and " + (n - 10) + " more" :
        fit.tall.join(", ");
      said.push("has " + (n === 1 ? "a row" : "rows") + " too tall to keep on one page of the " +
        Math.round(block.height) + " px text block (row" + (n > 1 ? "s " : " ") + shown + "), so " +
        (n === 1 ? "it starts" : "each starts") + " a new page and may break across pages. Shorter " +
        "text or smaller type keeps rows whole.");
    }
    if (!said.length) return;
    const msg = "chef: " + nameOf(table) + " " + said.join(" It also ") + " (found by chf_kable.js " +
      "in the browser, where chf_kable()'s estimate missed it)";
    toR(msg);
  };

  // ---------------------------------------------------------------------------------------------
  // Skipped by paged.js (chef#38). paged.js 0.1.43 sets aside, as not displayed, every element with
  // a `style` attribute that names no `display` (UndisplayedFilter), and gives an element's
  // `break-after: avoid` to the next element it has not set aside, as data-previous-break-after.
  // kableExtra writes a style on the table tag, so a heading's rule skips the table and lands on
  // the element after it, a paragraph as a rule. When that paragraph is the first thing past the
  // end of a page, paged.js keeps it with "the element before it", the table, by starting the next
  // page at the table's start: on a table resumed from an earlier page that leaves a blank page
  // and prints the caption and first rows again. After paged.js has written those rules, the one
  // on the first element not set aside after each chf_kable() table is taken off, unless an
  // element right before that element asks for it itself. The table stays set aside, so the
  // overflow still starts at the table where the table is first past a page's end, and `moved()`
  // keeps the heading with it; given a `display` instead, the table took the heading's rule,
  // paged.js started that overflow at the heading, and `moved()` never saw it (code-check round 1).

  // The element after `node` as paged.js finds it (elementAfter()): its next sibling, or the next
  // sibling of the nearest ancestor that has one.
  const after = node => {
    for (let n = node; n; n = n.parentElement) {
      if (n.nextElementSibling) return n.nextElementSibling;
    }
    return null;
  };
  const unskipped = parsed => parsed.querySelectorAll("table.chf-kable").forEach(table => {
    if (!table.dataset.undisplayed) return;
    let next = after(table);
    while (next && next.dataset.undisplayed) next = after(next);
    if (!next || next.dataset.previousBreakAfter !== "avoid") return;
    // The elements straight before `next`: its previous sibling, and the last element inside
    // that, at every depth. One of them with the rule gave it to `next` itself.
    for (let x = next.previousElementSibling; x; x = x.lastElementChild) {
      if (x.dataset.breakAfter === "avoid") return;
    }
    next.removeAttribute("data-previous-break-after");
  });

  // Fonts first: paged.js loads the document's fonts only after beforeParsed, so a web font would be
  // measured in its fallback. Then each table, alone, so one that fails is left as R wrote it.
  const fitAll = async content => {
    const tables = Array.from(content.querySelectorAll("table.chf-kable")).filter(t => bodyRows(t).length);
    if (!tables.length) return;
    await Promise.all(Array.from(document.fonts || []).filter(f => f.status !== "loaded")
      .map(f => f.load().catch(() => null)));
    const block = textBlock();
    for (const table of tables) {
      try {
        const fit = fitOf(table, block);
        if (fit) apply(table, fit, block);
      } catch (e) {
        // Said in R, so a check that could not run does not read as one that found nothing.
        toR("chef: chf_kable.js could not measure " + nameOf(table) + ", which prints as chf_kable() " +
          "marked it: " + e);
      }
    }
  };

  window.Paged.registerHandlers(class extends window.Paged.Handler {
    // paged.js awaits the promise returned here before it reads the content. It must never reject:
    // a rejection stops paged.js, and the print waits until its timeout.
    beforeParsed(content) {
      return fitAll(content).catch(e => {
        toR("chef: chf_kable.js could not measure the tables, which print as chf_kable() marked " +
          "them: " + e);
      });
    }

    // After paged.js's own handlers, registered before this one, have written the break rules.
    afterParsed(parsed) {
      try {
        unskipped(parsed);
      } catch (e) {
        toR("chef: chf_kable.js could not take a heading's rule off the element after a table, so " +
          "a table right after a heading may print its caption twice: " + e);
      }
    }

    onOverflow(overflow, rendered, bounds) {
      try {
        const range = moved(overflow, rendered);
        if (range) return range;
      } catch (e) {
        // Said in R: left where it overflowed, the table's caption can be lost (#34).
        toR("chef: chf_kable.js could not move a table whose first row does not fit below its " +
          "caption: " + e);
        return undefined;
      }
      try {
        return kept(overflow, rendered, bounds);
      } catch (e) {
        // Said in R: left as it overflowed, the print can run until its timeout (#66).
        toR("chef: chf_kable.js could not keep a row on its page that fits there only without the " +
          "rows after it: " + e);
        return undefined;
      }
    }
  });
})();
