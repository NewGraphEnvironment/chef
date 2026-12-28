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
// * the colour behind the table's rows: `--chf-bg` on the wrapper, measured from the table's body
//   up, once per table, so a colour lt or the page gives a cell or a row is left to CSS (chf_lt.css, rules
//   with no specificity) and shows as it is.
//
// * room for an open filter box or lt's column menu, which open inside the header and reach below
//   it: the wrapper scrolls sideways (`overflow-x: auto`), so it cuts whatever passes its bottom,
//   as a box does once a filter leaves few rows (chef#116). While a box is open the wrapper's
//   `min-height` reaches the box's bottom, and the box is shifted sideways into the wrapper's
//   width; both are measured when the box opens, whenever it changes size, and whenever the
//   table is redrawn or a label cell changes size, which moves its cell. The height is given
//   back when no box is open, but after the press that closed one ends with its click: lt closes a
//   box on `pointerdown`, and the page moving up under the pointer would have the click land on
//   something else. A box of a detail table nested in a row is left to that table.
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
    // k may be 0: no column is frozen, and the colour behind the table is still measured.
    if (!(k >= 0)) return;
    tbl._chfFreeze = true;
    var watched = [], pendingMark = false, pendingBg = false, mq = null;
    var shown = [], pendingRoom = false, pressed = false, noClick = 0;
    var pressEnds = ["click", "pointercancel", "contextmenu", "keydown"];

    // The row group cells and the data cells of a row; null for a row of one wide cell. A cell
    // not on show (a column hidden through lt's column menu) is no column.
    function split(row, nGrp) {
      var grp = [], data = [], off = [];
      for (var i = 0; i < row.cells.length; i++) {
        var c = row.cells[i];
        if (c.colSpan > 1) return null;
        if (!c.getClientRects().length) { off.push(c); continue; }
        (c.tagName === "TH" && c.classList.contains("lt-row-group") ? grp : data).push(c);
      }
      if (row.classList.contains("lt-plot-foot")) {
        grp = data.slice(0, nGrp);
        data = data.slice(nGrp);
      }
      return { grp: grp, data: data, off: off };
    }

    // Mark a cell as frozen column `col`, as the frozen group cell (`col` 0), or as neither
    // (`col` null): a cell's mark changes when a column is hidden or shown again.
    function mark(cell, col) {
      var c = col ? String(col) : null;
      if (cell.getAttribute("data-chf-col") !== c) {
        if (c) cell.setAttribute("data-chf-col", c); else cell.removeAttribute("data-chf-col");
      }
      cell.classList.toggle("chf-frz", !!c);
      cell.classList.toggle("chf-frz-g", col === 0);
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
      document.removeEventListener("transitionend", onEase);
      pops.disconnect();
      boxRo.disconnect();
      document.removeEventListener("pointerdown", onDown, true);
      document.removeEventListener("pointerup", onUp, true);
      document.removeEventListener("pointermove", onMove, true);
      for (var q = 0; q < pressEnds.length; q++) document.removeEventListener(pressEnds[q], pressOver, true);
      clearTimeout(noClick);
      return true;
    }

    // From the table's first body up, for the footer's rows from the footer up, and for the header
    // from the table up: a colour on the body, the footer or the table counts where it shows behind
    // those rows in a table chef does not freeze.
    function updateBg() {
      if (gone()) return;
      set("--chf-bg", behind(tbl.tBodies[0] || tbl));
      set("--chf-bg-foot", behind(tbl.tFoot || tbl));
      // The header from the table up: chef paints the header itself, and a colour on the body
      // alone is not behind it.
      set("--chf-bg-head", behind(tbl));
    }

    function markAll() {
      if (gone()) return;
      var head = tbl.tHead ? tbl.tHead.rows : [];
      if (!head.length) return;
      var label = split(head[head.length - 1], 0);
      if (!label) return;
      // Not on show (a hidden tab): nothing to measure yet. The ResizeObserver on the table runs
      // this again when it is shown.
      if (!label.data.length) return;
      var nGrp = label.grp.length, x = 0;
      // Widths in layout pixels, which `left` is laid out in: under a `transform: scale()` the
      // drawn width differs, by the same factor across the table.
      // `offsetWidth` is rounded to a whole pixel, so a ratio within 1% of 1 is no transform.
      var scale = tbl.offsetWidth ? tbl.getBoundingClientRect().width / tbl.offsetWidth : 1;
      if (!(scale > 0) || Math.abs(scale - 1) < 0.01) scale = 1;
      var width = function (c) { return c.getBoundingClientRect().width / scale; };
      // One group column is frozen at the left edge, the data columns after it; with more, the
      // group columns scroll away. Only as many of the k columns as fit in half the box are
      // frozen: on a narrow screen frozen columns as wide as the box would leave the rest of the
      // table no room to scroll into view.
      if (nGrp === 1) x = width(label.grp[0]);
      var room = wrap.clientWidth / 2, n = 0;
      for (var j = 0; j < k && j < label.data.length; j++) {
        var cw = width(label.data[j]);
        if (x + cw > room) break;
        set("--chf-left-" + (j + 1), x + "px");
        x += cw;
        n = j + 1;
      }
      if (nGrp === 1 && !n && width(label.grp[0]) > room) nGrp = -1;
      // With no column to freeze, a group column is not frozen either.
      if (k === 0) nGrp = -1;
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
        for (var d = 0; d < all[a].data.length; d++) mark(all[a].data[d], d < n ? d + 1 : null);
        for (var g = 0; g < all[a].grp.length; g++) mark(all[a].grp[g], nGrp === 1 ? 0 : null);
        for (var h = 0; h < all[a].off.length; h++) mark(all[a].off[h], null);
      }
      if (!wrap.classList.contains("chf-frozen")) wrap.classList.add("chf-frozen");
    }

    function scheduleMark() {
      if (pendingMark) return;
      pendingMark = true;
      requestAnimationFrame(function () {
        pendingMark = false;
        markAll();
        // A redraw lays the columns out again, which can move an open box's cell sideways or the
        // header's height without changing the box's own size.
        if (shown.length) room();
      });
    }
    // The boxes open in this table's own header: a filter box (`.lti-pop-panel`, in a header cell or
    // a chip above the table) or a menu (`.lti-menu`: the columns, the download formats).
    function openBoxes() {
      var all = wrap.querySelectorAll(".lti-pop-panel, .lti-menu"), out = [];
      for (var i = 0; i < all.length; i++) {
        if (!all[i].hidden && all[i].closest(".lt-wrap") === wrap) out.push(all[i]);
      }
      return out;
    }

    function room() {
      if (gone()) return;
      var open = openBoxes();
      for (var i = 0; i < shown.length; i++) {
        if (open.indexOf(shown[i]) < 0) {
          boxRo.unobserve(shown[i]);
          shown[i].style.transform = "";
        }
      }
      for (var o = 0; o < open.length; o++) if (shown.indexOf(open[o]) < 0) boxRo.observe(open[o]);
      shown = open;
      if (!open.length) {
        // Not while a press is under way: it may be the press that closed the box.
        if (!pressed) set("min-height", "");
        return;
      }
      // In layout pixels, which `min-height` and `translateX()` are laid out in (see markAll).
      var wr = wrap.getBoundingClientRect();
      var scale = wrap.offsetWidth ? wr.width / wrap.offsetWidth : 1;
      if (!(scale > 0) || Math.abs(scale - 1) < 0.01) scale = 1;
      var left = Math.max(wr.left + wrap.clientLeft * scale, 0);
      var right = Math.min(wr.left + (wrap.clientLeft + wrap.clientWidth) * scale, root.innerWidth || Infinity);
      var bottom = 0;
      for (var b = 0; b < open.length; b++) {
        // lt places a box on opening, flipping it to the right edge of its cell where it would pass
        // the wrapper's; the shift is chef's, measured from where lt put it.
        open[b].style.transform = "";
        var r = open[b].getBoundingClientRect(), dx = 0;
        if (r.right > right) dx = right - r.right;
        if (r.left + dx < left) dx = left - r.left;
        if (dx) open[b].style.transform = "translateX(" + dx / scale + "px)";
        bottom = Math.max(bottom, (r.bottom - wr.top) / scale + wrap.scrollTop);
      }
      // The wrapper's borders and its sideways scrollbar are below the box too.
      set("min-height", Math.ceil(bottom + wrap.offsetHeight - wrap.clientHeight) + "px");
    }
    function scheduleRoom() {
      if (pendingRoom) return;
      pendingRoom = true;
      requestAnimationFrame(function () { pendingRoom = false; room(); });
    }
    // A press is under way from pointerdown until its click has been sent: a mouse sends it in the
    // task that sends pointerup, a touch screen later, as an event of its own. A press can also end
    // with no click: cancelled (a touch that turned into a scroll), in a native menu
    // (contextmenu, which can take the release too), or with another button, which lets it go a
    // second after the release. Whatever was expected, a key, or a mouse moving with no button
    // held, says no press is under way; not a key held through the press (a modifier, as for
    // Shift-click, or a key's repeat). Each press starts afresh, so an earlier press's second
    // does not end it.
    function onDown() {
      clearTimeout(noClick);
      pressed = true;
    }
    function onUp() {
      if (!pressed) return;
      clearTimeout(noClick);
      noClick = setTimeout(pressOver, 1000);
    }
    function onMove(e) {
      if (pressed && e.pointerType === "mouse" && e.buttons === 0) pressOver();
    }
    function pressOver(e) {
      if (!pressed) return;
      if (e && e.type === "keydown" && (e.repeat || /^(Shift|Control|Alt|Meta)$/.test(e.key))) return;
      clearTimeout(noClick);
      pressed = false;
      // After the click, or the key, has reached what it was sent to.
      setTimeout(room, 0);
    }

    function scheduleBg() {
      if (pendingBg) return;
      pendingBg = true;
      requestAnimationFrame(function () { pendingBg = false; updateBg(); });
    }

    var ro = new ResizeObserver(scheduleMark);
    // The table itself too (shown after being drawn hidden, or hidden again), and the box, whose
    // width sets how many columns fit.
    ro.observe(tbl);
    ro.observe(wrap);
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
    // A theme switch that eases its colours is read again when the easing ends.
    document.addEventListener("transitionend", onEase);
    function onEase(e) {
      if (gone()) return;
      if (e.propertyName === "background-color" && !(e.target.closest && e.target.closest(FROZEN))) scheduleBg();
    }
    // A box opening or closing is acted on before the page is drawn again, so the wrapper never
    // shows a vertical scrollbar, which would narrow it and unfreeze a column; a box that changes
    // size while open, in the next frame.
    var boxRo = new ResizeObserver(scheduleRoom);
    var pops = new MutationObserver(function (ms) {
      for (var i = 0; i < ms.length; i++) {
        var t = ms[i].target;
        if (t.matches && t.matches(".lti-pop-panel, .lti-menu") && t.closest(".lt-wrap") === wrap) return room();
      }
    });
    pops.observe(wrap, { attributes: true, attributeFilter: ["hidden"], subtree: true });
    document.addEventListener("pointerdown", onDown, true);
    document.addEventListener("pointerup", onUp, true);
    document.addEventListener("pointermove", onMove, true);
    for (var q = 0; q < pressEnds.length; q++) document.addEventListener(pressEnds[q], pressOver, true);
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
