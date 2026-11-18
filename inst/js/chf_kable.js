// chef: in the paged PDF, a chf_kable() table whose first row does not fit below its caption and
// header moves whole to the next page, caption included (chef#34, research/table-engine.md in the
// source repository). Rows are kept whole (chf_kable.css), so such a row moves to the next page
// alone; the part left behind holds the caption and header with no row, and pagedown's
// RepeatingTableHeadersHandler hides it, caption and all. This handler runs after pagedown's,
// takes that part off the page and starts the next page at the table. It moves, with the table:
// the caption-only tables a caption of several pieces leaves in front of it, and a heading kept
// with it by `break-after: avoid`. It does nothing:
//   * outside paged.js (the web book, Shiny), where `Paged` is undefined;
//   * when the table, or a heading moving with it, is the first thing on its page, since moving
//     it would only move it again;
//   * for a table already moved once, or a table resumed from an earlier page;
//   * when the part left behind holds a row, which keeps the caption.
(function () {
  if (typeof window === "undefined" || !window.Paged || !window.Paged.registerHandlers) return;

  const moved = new Set();

  const hasRow = table => table.querySelector(":scope > tbody > tr") !== null;
  const hidden = el => el.closest("[style*='visibility: hidden']") !== null;

  // Whether anything that prints sits on the page before `el`: text, or an image or the like.
  const contentBefore = (area, el) => {
    const walker = document.createTreeWalker(area, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    for (let n = walker.nextNode(); n; n = walker.nextNode()) {
      if (n === el || el.contains(n)) return false;
      if (!(el.compareDocumentPosition(n) & Node.DOCUMENT_POSITION_PRECEDING)) return false;
      if (n.contains(el)) continue;
      const host = n.nodeType === Node.TEXT_NODE ? n.parentElement : n;
      if (!host || hidden(host)) continue;
      if (n.nodeType === Node.TEXT_NODE ? n.textContent.trim().length > 0 :
        n.matches("img, svg, canvas, video, iframe, object, embed")) return true;
    }
    return false;
  };

  const move = (pageElement, breakToken) => {
    if (!breakToken || !breakToken.node) return;
    const node = breakToken.node;
    const el = node.nodeType === Node.ELEMENT_NODE ? node : node.parentElement;
    const table = el && el.closest("table.chf-kable");
    if (!table || !table.dataset.ref || moved.has(table.dataset.ref)) return;
    const frag = pageElement.querySelector("[data-ref='" + table.dataset.ref + "']");
    // Not on this page (pagedown moved it already), resumed from an earlier page, or holding a row.
    if (!frag || frag.hasAttribute("data-split-from")) return;
    if (hasRow(frag) && frag.style.visibility !== "hidden") return;
    // The first element to move: caption-only chf-kable tables just before the table (a caption of
    // several pieces, which the browser lifts out), then a heading or other element right before
    // them with `break-after: avoid`, which paged.js records on that element as data-break-after.
    // (It does not record it on the table, which it marks undisplayed.)
    let start = table;
    for (let p = start.previousElementSibling; p && p.matches("table.chf-kable") && !hasRow(p);
      p = p.previousElementSibling) start = p;
    for (let i = 0, p = start.previousElementSibling; i < 3 && p && p.dataset.breakAfter === "avoid";
      i++, p = start.previousElementSibling) start = p;
    const first = pageElement.querySelector("[data-ref='" + start.dataset.ref + "']");
    const area = pageElement.querySelector(".pagedjs_page_content");
    if (!first || !area || !contentBefore(area, first)) return;
    // Take the moving elements off this page, and the line spacer pagedown hid after the table.
    const spacer = frag.nextSibling;
    if (spacer && spacer.style && spacer.style.visibility === "hidden") spacer.remove();
    for (let s = start; s; s = s.nextElementSibling) {
      const r = pageElement.querySelector("[data-ref='" + s.dataset.ref + "']");
      if (r) r.remove();
      if (s === table) break;
    }
    moved.add(table.dataset.ref);
    breakToken.node = start;
    breakToken.offset = 0;
  };

  window.Paged.registerHandlers(class extends window.Paged.Handler {
    afterPageLayout(pageElement, page, breakToken) {
      try {
        move(pageElement, breakToken);
      } catch (e) {
        console.warn("chef: chf_kable.js could not move a table: " + e);
      }
    }
  });
})();
