// chef: in the paged PDF, a chf_kable() table whose first row does not fit below its caption and
// header moves whole to the next page, caption included (chef#34, research/table-engine.md in the
// source repository). Rows are kept whole (chf_kable.css), so such a row would move to the next
// page alone, and pagedown's RepeatingTableHeadersHandler hides the part left behind, which holds
// only the caption and header. This handler runs when paged.js finds where the page overflows: if
// the overflow takes every body row of the table on the page, it starts the overflow before the
// table instead, so paged.js cuts the whole table from the page before any other handler reads
// the page (the table of contents, running heads and page references then name the page the table
// prints on). It moves, with the table, a heading kept with it by `break-after: avoid` and the
// section that heading opens. It does nothing:
//   * outside paged.js (the web book, Shiny), where `Paged` is undefined;
//   * when the table, or what moves with it, is the first thing on its page: the next page would
//     start where this one did, and paged.js would then end the layout, dropping the rest;
//   * for a table resumed from an earlier page;
//   * when a body row, or the start of one, stays on the page, which keeps the caption.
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
    // did, and paged.js then ends the whole layout, dropping everything after it.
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
