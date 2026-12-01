// chef: frozen columns for chf_lt() tables.
//
// chf_lt() marks a table's wrapper `data-chf-freeze="k"` and writes, through lt_css(), rules that
// take effect once the wrapper has the class `chf-frozen`: a cell marked `chf-frz` with
// `data-chf-col="j"` sticks at `left: var(--chf-left-j)`, a cell marked `chf-frz-g` (a single
// group column) at the left edge; a frozen cell takes its row's colour, and a row with no colour
// of its own takes `--chf-bg`, the colour behind the table, so what scrolls under a frozen cell
// stays hidden. What depends on the page as drawn is decided here, in the browser, not by R at
// knit time (chef#79, code check):
//
// * which cells are column j: the first k data cells of each row, after the row group's cells.
//   In lt's rowspan mode a group's <th> opens only its first rows, a footer plot row writes empty
//   <td>s for the group columns, and a row made of one wide cell (a separator, a detail row, a
//   note, the pager) is no column at all;
// * where each column starts: `--chf-left-j` on the wrapper, from the label row's widths;
// * the colour behind the table: `--chf-bg` on the wrapper, measured from the wrapper up, once
//   per table, so a colour lt or the page gives a cell or a row is left to CSS (chf_lt.css, rules
//   with no specificity) and shows as it is.
//
// The cells are marked again when lt redraws the table (paging, filtering, sorting replace the
// whole body) and when a cell in the label row changes size; `--chf-bg` is measured again on any
// change elsewhere in the page, since a theme can switch through any attribute or a new
// stylesheet. The class goes on last, so a page without this script freezes nothing. Once its
// table has left the page (a Shiny re-render replaces it), a table's observers are disconnected.
//
// Each table is reached through lt's plugin seam, `LT.onMount`, which lt calls for every table it
// draws, a Shiny render included. lt keeps the list it finds, so this works whether it loads before
// lt (a knit puts it in the page head) or after; tables drawn before it loaded are found by a scan.
// Only a table whose own wrapper is frozen is set up: lt draws a row's detail as a table nested in
// the row, inside the outer table's wrapper.
(function (root) {
  "use strict";
  if (typeof document === "undefined" || typeof ResizeObserver === "undefined" ||
      typeof MutationObserver === "undefined") return;

  var FROZEN = ".lt-wrap[data-chf-freeze]";

  // A computed colour as [r, g, b, a], or null. A colour the browser keeps in another notation
  // (`oklch()`, `color()`) is read back through a one-pixel canvas.
  var px = null;
  function rgba(c) {
    if (!c || c === "transparent") return [0, 0, 0, 0];
    var m = /^rgba?\(([^)]+)\)$/.exec(c);
    if (m) {
      var p = m[1].split(/[ ,/]+/).filter(Boolean).map(parseFloat);
      return [p[0], p[1], p[2], p.length > 3 ? p[3] : 1];
    }
    if (!px) {
      var cv = document.createElement("canvas");
      cv.width = cv.height = 1;
      px = cv.getContext("2d", { willReadFrequently: true });
    }
    if (!px) return null;
    px.clearRect(0, 0, 1, 1);
    px.fillStyle = "rgba(0, 0, 0, 0)";
    px.fillStyle = c;
    px.fillRect(0, 0, 1, 1);
    var d = px.getImageData(0, 0, 1, 1).data;
    return [d[0], d[1], d[2], d[3] / 255];
  }

  // The opaque colour seen through `el`: its own and its ancestors' backgrounds laid over one
  // another until one is opaque, over the browser's own page colour there (`Canvas`, which follows
  // the page's `color-scheme`) when none is.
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
    if (!layers.length || layers[layers.length - 1][3] < 1) {
      var probe = document.createElement("div");
      probe.style.cssText = "position:absolute;width:0;height:0;background-color:Canvas";
      (el || document.body).appendChild(probe);
      var cv = rgba(getComputedStyle(probe).backgroundColor);
      probe.remove();
      if (cv && cv[3] >= 1) out = cv.slice(0, 3);
    }
    for (var i = layers.length - 1; i >= 0; i--) {
      var a = layers[i][3];
      for (var j = 0; j < 3; j++) out[j] = layers[i][j] * a + out[j] * (1 - a);
    }
    return "rgb(" + out.map(Math.round).join(", ") + ")";
  }

  function setup(tbl) {
    if (!tbl || tbl._chfFreeze) return;
    // The table's own wrapper, not an outer one it is nested in.
    var wrap = tbl.parentElement;
    if (!wrap || !wrap.matches || !wrap.matches(FROZEN)) return;
    var k = parseInt(wrap.getAttribute("data-chf-freeze"), 10);
    if (!(k > 0)) return;
    tbl._chfFreeze = true;
    var watched = [], pendingMark = false, pendingBg = false, mq = null;

    // The row group cells and the data cells of a row; null for a row of one wide cell. A cell
    // not on show (a column hidden through lt's column menu) is no column.
    function split(row, nGrp) {
      var grp = [], data = [];
      for (var i = 0; i < row.cells.length; i++) {
        var c = row.cells[i];
        if (c.colSpan > 1) return null;
        if (!c.getClientRects().length) continue;
        (c.tagName === "TH" && c.classList.contains("lt-row-group") ? grp : data).push(c);
      }
      if (row.classList.contains("lt-plot-foot")) {
        grp = data.slice(0, nGrp);
        data = data.slice(nGrp);
      }
      return { grp: grp, data: data };
    }

    function mark(cell, col) {
      if (col) {
        if (!cell.classList.contains("chf-frz")) cell.classList.add("chf-frz");
        if (cell.getAttribute("data-chf-col") !== String(col)) cell.setAttribute("data-chf-col", col);
      } else if (!cell.classList.contains("chf-frz-g")) {
        cell.classList.add("chf-frz-g");
      }
    }

    function set(prop, value) {
      if (wrap.style.getPropertyValue(prop) !== value) wrap.style.setProperty(prop, value);
    }

    function gone() {
      if (tbl.isConnected) return false;
      ro.disconnect();
      own.disconnect();
      page.disconnect();
      if (mq && mq.removeEventListener) mq.removeEventListener("change", scheduleBg);
      return true;
    }

    function updateBg() {
      if (gone()) return;
      set("--chf-bg", behind(wrap));
    }

    function markAll() {
      if (gone()) return;
      var head = tbl.tHead ? tbl.tHead.rows : [];
      if (!head.length) return;
      var label = split(head[head.length - 1], 0);
      if (!label) return;
      var nGrp = label.grp.length, x = 0;
      // One group column is frozen at the left edge, the data columns after it; with more, the
      // group columns scroll away.
      if (nGrp === 1) x = label.grp[0].getBoundingClientRect().width;
      for (var j = 0; j < k && j < label.data.length; j++) {
        set("--chf-left-" + (j + 1), x + "px");
        x += label.data[j].getBoundingClientRect().width;
      }
      var watch = label.data.slice(0, k).concat(nGrp === 1 ? label.grp : []);
      for (var w = 0; w < watch.length; w++) {
        if (watched.indexOf(watch[w]) < 0) {
          watched.push(watch[w]);
          ro.observe(watch[w]);
        }
      }
      var all = [label], parts = [tbl.tBodies, tbl.tFoot ? [tbl.tFoot] : []];
      for (var p = 0; p < parts.length; p++) {
        for (var b = 0; b < parts[p].length; b++) {
          for (var r = 0; r < parts[p][b].rows.length; r++) {
            var s = split(parts[p][b].rows[r], nGrp);
            if (s) all.push(s);
          }
        }
      }
      for (var a = 0; a < all.length; a++) {
        for (var d = 0; d < k && d < all[a].data.length; d++) mark(all[a].data[d], d + 1);
        if (nGrp === 1 && all[a].grp.length === 1) mark(all[a].grp[0]);
      }
      if (!wrap.classList.contains("chf-frozen")) wrap.classList.add("chf-frozen");
    }

    function scheduleMark() {
      if (pendingMark) return;
      pendingMark = true;
      requestAnimationFrame(function () { pendingMark = false; markAll(); });
    }
    function scheduleBg() {
      if (pendingBg) return;
      pendingBg = true;
      requestAnimationFrame(function () { pendingBg = false; updateBg(); });
    }

    var ro = new ResizeObserver(scheduleMark);
    // lt's redraws replace rows or the whole body: watch the table, which stays.
    var own = new MutationObserver(scheduleMark);
    own.observe(tbl, { childList: true, subtree: true });
    // Anything else in the page may change the colour behind the table: any attribute (a theme
    // class, `data-bs-theme`), a stylesheet added or removed. Changes inside a frozen table's
    // wrapper are chef's or lt's own, and are left out, so two tables cannot set each other off.
    var page = new MutationObserver(function (ms) {
      for (var i = 0; i < ms.length; i++) {
        var t = ms[i].target;
        if (!(t.closest && t.closest(FROZEN))) return scheduleBg();
      }
    });
    page.observe(document.documentElement, { attributes: true, childList: true, subtree: true });
    if (root.matchMedia) {
      mq = root.matchMedia("(prefers-color-scheme: dark)");
      if (mq.addEventListener) mq.addEventListener("change", scheduleBg);
    }
    updateBg();
    markAll();
  }

  var LT = root.LT = root.LT || {};
  (LT.onMount = LT.onMount || []).push(function (tbl) { setup(tbl); });

  function scan() {
    var ts = document.querySelectorAll(FROZEN + " > .lt-table");
    for (var i = 0; i < ts.length; i++) setup(ts[i]);
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", scan);
  } else {
    scan();
  }
})(typeof window !== "undefined" ? window : this);
