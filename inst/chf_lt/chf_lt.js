// chef: frozen columns for chf_lt() tables.
//
// chf_lt() marks a table's wrapper `data-chf-freeze="k"` and writes, through lt_css(), sticky
// rules for its first k columns whose `left` reads `--chf-left-1` to `--chf-left-k`, and which
// apply once the wrapper has the class `chf-frozen`. This script sets those variables on the
// wrapper, then the class, from the widths of the column-label row (the last header
// row), and again whenever one of those cells changes size: a reader dragging a column wider, a
// font arriving. A fixed `left` left gaps or overlaps (chef#75, probe_lt_frozen.R). The variables
// sit on the wrapper because lt replaces the whole body on every redraw (paging, filtering,
// sorting), so anything written on body cells is lost.
//
// Each table is reached through lt's plugin seam, `LT.onMount`, which lt calls for every table it
// draws, a Shiny render included. lt keeps the list it finds, so this works whether it loads before
// lt (a knit puts it in the page head) or after; tables drawn before it loaded are found by a scan.
(function (root) {
  "use strict";
  if (typeof document === "undefined" || typeof ResizeObserver === "undefined") return;

  function setup(tbl) {
    if (!tbl || tbl._chfFreeze || !tbl.closest) return;
    var wrap = tbl.closest(".lt-wrap[data-chf-freeze]");
    if (!wrap) return;
    var k = parseInt(wrap.getAttribute("data-chf-freeze"), 10);
    if (!(k > 0)) return;
    tbl._chfFreeze = true;
    var watched = [];
    var ro = new ResizeObserver(function () { measure(); });
    function measure() {
      var rows = tbl.tHead ? tbl.tHead.rows : [];
      if (!rows.length) return;
      // In lt's rowspan mode the label row opens with a heading per group column. One group
      // column is frozen too, at the left edge (chf_lt()'s rules for `.chf-frozen-group`), and
      // the data columns' offsets start after it; with more, the group columns scroll away.
      var all = rows[rows.length - 1].cells, groups = [], cells = [];
      for (var i = 0; i < all.length; i++) {
        (all[i].classList.contains("lt-row-group") ? groups : cells).push(all[i]);
      }
      wrap.classList.toggle("chf-frozen-group", groups.length === 1);
      var x = groups.length === 1 ? groups[0].getBoundingClientRect().width : 0;
      if (groups.length === 1 && watched.indexOf(groups[0]) < 0) {
        watched.push(groups[0]);
        ro.observe(groups[0]);
      }
      for (var j = 0; j < k && j < cells.length; j++) {
        wrap.style.setProperty("--chf-left-" + (j + 1), x + "px");
        x += cells[j].getBoundingClientRect().width;
        if (watched.indexOf(cells[j]) < 0) {
          watched.push(cells[j]);
          ro.observe(cells[j]);
        }
      }
      // The sticky rules wait for this, so a page without this script freezes nothing.
      wrap.classList.add("chf-frozen");
    }
    measure();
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
