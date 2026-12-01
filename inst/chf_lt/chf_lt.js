// chef: frozen columns for chf_lt() tables.
//
// chf_lt() marks a table's wrapper `data-chf-freeze="k"` and writes, through lt_css(), rules that
// make a cell sticky once the wrapper has the class `chf-frozen`: a cell marked `chf-frz` with
// `data-chf-col="j"` at `left: var(--chf-left-j)`, and a cell marked `chf-frz-g` (a single group
// column) at the left edge. Everything that depends on the page as drawn is decided here, in the
// browser, not by R at knit time (chef#79, code check):
//
// * which cells are column j: the first k data cells of each row, after the row group's cells.
//   In lt's rowspan mode a group's <th> opens only its first rows, a footer plot row writes empty
//   <td>s for the group columns, and a row made of one wide cell (a separator, a note, the pager)
//   is no column at all;
// * where each column starts: `--chf-left-j` on the wrapper, from the label row's widths;
// * what lies behind a frozen cell: the colour of its row, or whatever shows through it (a stripe,
//   a highlighted row, a dark theme), painted on the cell so the columns scrolling under it stay
//   hidden.
//
// It all runs again when lt redraws the table (paging, filtering, sorting replace the whole body),
// when a cell in the label row changes size (a reader dragging a column wider, a font arriving),
// and when the page's colours may have changed (a theme switch). The class goes on last, so a page
// without this script freezes nothing.
//
// Each table is reached through lt's plugin seam, `LT.onMount`, which lt calls for every table it
// draws, a Shiny render included. lt keeps the list it finds, so this works whether it loads before
// lt (a knit puts it in the page head) or after; tables drawn before it loaded are found by a scan.
(function (root) {
  "use strict";
  if (typeof document === "undefined" || typeof ResizeObserver === "undefined" ||
      typeof MutationObserver === "undefined") return;

  // A computed colour as [r, g, b, a], or null.
  function rgba(c) {
    var m = /rgba?\(([^)]+)\)/.exec(c || "");
    if (!m) return null;
    var p = m[1].split(/[ ,/]+/).filter(Boolean).map(parseFloat);
    return [p[0], p[1], p[2], p.length > 3 ? p[3] : 1];
  }

  // The opaque colour seen through `el`: its background and each ancestor's, laid over one
  // another until one is opaque.
  function behind(el) {
    var layers = [];
    for (var e = el; e && e.nodeType === 1; e = e.parentElement) {
      var c = rgba(getComputedStyle(e).backgroundColor);
      if (c && c[3] > 0) {
        layers.push(c);
        if (c[3] >= 1) break;
      }
    }
    var out = [255, 255, 255];
    for (var i = layers.length - 1; i >= 0; i--) {
      var a = layers[i][3];
      for (var j = 0; j < 3; j++) out[j] = layers[i][j] * a + out[j] * (1 - a);
    }
    return "rgb(" + out.map(Math.round).join(", ") + ")";
  }

  function setup(tbl) {
    if (!tbl || tbl._chfFreeze || !tbl.closest) return;
    var wrap = tbl.closest(".lt-wrap[data-chf-freeze]");
    if (!wrap) return;
    var k = parseInt(wrap.getAttribute("data-chf-freeze"), 10);
    if (!(k > 0)) return;
    tbl._chfFreeze = true;
    var watched = [], pending = false;

    // The row group cells and the data cells of a row; null for a row of one wide cell.
    function split(row, nGrp) {
      var grp = [], data = [];
      for (var i = 0; i < row.cells.length; i++) {
        var c = row.cells[i];
        if (c.colSpan > 1) return null;
        (c.tagName === "TH" && c.classList.contains("lt-row-group") ? grp : data).push(c);
      }
      if (row.classList.contains("lt-plot-foot")) {
        grp = data.slice(0, nGrp);
        data = data.slice(nGrp);
      }
      return { grp: grp, data: data };
    }

    // Paint a frozen cell with what lies behind it, read with chef's own paint taken off, so a
    // colour lt or the page gives the cell or its row is what shows.
    function paint(cell) {
      if (cell.dataset.chfBg && cell.style.backgroundColor === cell.dataset.chfBg) {
        cell.style.backgroundColor = "";
      }
      cell.style.backgroundColor = behind(cell);
      cell.dataset.chfBg = cell.style.backgroundColor;
    }

    function mark(cell, col) {
      if (col) {
        cell.classList.add("chf-frz");
        cell.setAttribute("data-chf-col", col);
      } else {
        cell.classList.add("chf-frz-g");
      }
      paint(cell);
    }

    function apply() {
      var head = tbl.tHead ? tbl.tHead.rows : [];
      if (!head.length) return;
      var label = split(head[head.length - 1], 0);
      if (!label) return;
      var nGrp = label.grp.length, x = 0;
      // One group column is frozen at the left edge, the data columns after it; with more, the
      // group columns scroll away.
      if (nGrp === 1) x = label.grp[0].getBoundingClientRect().width;
      for (var j = 0; j < k && j < label.data.length; j++) {
        wrap.style.setProperty("--chf-left-" + (j + 1), x + "px");
        x += label.data[j].getBoundingClientRect().width;
      }
      var watch = label.data.slice(0, k).concat(nGrp === 1 ? label.grp : []);
      for (var w = 0; w < watch.length; w++) {
        if (watched.indexOf(watch[w]) < 0) {
          watched.push(watch[w]);
          ro.observe(watch[w]);
        }
      }
      var rows = [], parts = [tbl.tBodies, tbl.tFoot ? [tbl.tFoot] : []];
      for (var p = 0; p < parts.length; p++) {
        for (var b = 0; b < parts[p].length; b++) {
          for (var r = 0; r < parts[p][b].rows.length; r++) rows.push(parts[p][b].rows[r]);
        }
      }
      var all = [label];
      for (var i = 0; i < rows.length; i++) {
        var s = split(rows[i], nGrp);
        if (s) all.push(s);
      }
      for (var a = 0; a < all.length; a++) {
        for (var d = 0; d < k && d < all[a].data.length; d++) mark(all[a].data[d], d + 1);
        if (nGrp === 1 && all[a].grp.length === 1) mark(all[a].grp[0]);
      }
      wrap.classList.add("chf-frozen");
    }

    function schedule() {
      if (pending) return;
      pending = true;
      requestAnimationFrame(function () { pending = false; apply(); });
    }

    var ro = new ResizeObserver(schedule);
    // lt's redraws replace rows or the whole body: watch the table, which stays.
    new MutationObserver(schedule).observe(tbl, { childList: true, subtree: true });
    // A theme switch changes a class or a style on the page. Changes inside any frozen table's
    // wrapper are chef's own paint and offsets, this table's or another's: reacting to them would
    // have two tables repaint each other without end.
    new MutationObserver(function (ms) {
      for (var i = 0; i < ms.length; i++) {
        var t = ms[i].target;
        if (!(t.closest && t.closest(".lt-wrap[data-chf-freeze]"))) return schedule();
      }
    }).observe(document.documentElement, {
      attributes: true, subtree: true, attributeFilter: ["class", "style", "data-theme"]
    });
    if (root.matchMedia) {
      var mq = root.matchMedia("(prefers-color-scheme: dark)");
      if (mq.addEventListener) mq.addEventListener("change", schedule);
    }
    apply();
  }

  var LT = root.LT = root.LT || {};
  (LT.onMount = LT.onMount || []).push(function (tbl) { setup(tbl); });

  function scan() {
    var ts = document.querySelectorAll(".lt-wrap[data-chf-freeze] .lt-table");
    for (var i = 0; i < ts.length; i++) setup(ts[i]);
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", scan);
  } else {
    scan();
  }
})(typeof window !== "undefined" ? window : this);
