// chef: in the paged PDF, a chf_kable() table whose first row does not fit below its caption and
// header moves whole to the next page, caption included (chef#34, research/table-engine.md in the
// source repository). Rows are kept whole (chf_kable.css), so such a row would move to the next
// page alone, and pagedown's RepeatingTableHeadersHandler hides the part left behind, which holds
// only the caption and header. This handler runs when paged.js finds where the page overflows: if
// the overflow takes every body row of the table on the page, it starts the overflow before the
// table instead, so paged.js cuts the whole table from the page before any other handler reads
// the page (the table of contents, running heads and page references then name the page the table
// prints on). It moves, with the table: the caption-only tables a caption of several pieces leaves
// in front of it, and a heading kept with it by `break-after: avoid`. It does nothing:
//   * outside paged.js (the web book, Shiny), where `Paged` is undefined;
//   * when the table, or a heading moving with it, is the first thing on its page, since the next
//     page would start where this one did;
//   * for a table resumed from an earlier page;
//   * when a body row, or the start of one, stays on the page, which keeps the caption.
(function () {
  if (typeof window === "undefined" || !window.Paged || !window.Paged.registerHandlers) return;

  const rows = table => Array.from(table.querySelectorAll(":scope > tbody > tr"));
  const hasRow = table => rows(table).length > 0;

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

  // The overflow, started before the table (and what moves with it) when it would take every
  // body row of a chf_kable() table off the page; otherwise undefined, which leaves it as it is.
  const moved = (overflow, rendered) => {
    if (!overflow || !rendered) return undefined;
    const c = overflow.startContainer;
    const at = c.nodeType === Node.ELEMENT_NODE ? (c.childNodes[overflow.startOffset] || c) : c;
    const el = at.nodeType === Node.ELEMENT_NODE ? at : at.parentElement;
    const table = el && el.closest("table.chf-kable");
    if (!table || !rendered.contains(table) || table.hasAttribute("data-split-from")) return undefined;
    // A row before the overflow's start, whole or begun, stays on the page with the caption.
    if (rows(table).some(tr => overflow.comparePoint(tr, 0) < 0)) return undefined;
    // The first element to move: caption-only chf-kable tables just before the table (a caption of
    // several pieces, which the browser lifts out), then a heading or other element right before
    // them with `break-after: avoid`, which paged.js records on that element as data-break-after.
    // (It does not record it on the table, which it marks undisplayed.) Only what is on this page.
    let start = table;
    for (let p = start.previousElementSibling; p && p.matches("table.chf-kable") && !hasRow(p);
      p = p.previousElementSibling) start = p;
    for (let i = 0, p = start.previousElementSibling; i < 3 && p && p.dataset.breakAfter === "avoid";
      i++, p = start.previousElementSibling) start = p;
    // What moves is the first content of its parent (a heading opening its section): move the
    // parent too, or an empty copy of it stays on the page, and with it the id bookdown gives a
    // section, which the table of contents and page references resolve. Not a parent begun on an
    // earlier page, nor past the page's own container.
    for (let p = start.parentElement; p && p !== rendered && rendered.contains(p) &&
      !p.hasAttribute("data-split-from") && !contentBefore(p, start); p = start.parentElement) start = p;
    if (!contentBefore(rendered, start)) return undefined;
    const range = overflow.cloneRange();
    range.setStartBefore(start);
    return range;
  };

  window.Paged.registerHandlers(class extends window.Paged.Handler {
    onOverflow(overflow, rendered) {
      try {
        return moved(overflow, rendered);
      } catch (e) {
        console.warn("chef: chf_kable.js could not move a table: " + e);
        return undefined;
      }
    }
  });
})();
