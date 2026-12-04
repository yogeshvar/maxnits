// MaxNits site: theme (print / paper), copy buttons, the exposure slider, prints developing on scroll.
(function () {
  var root = document.documentElement;
  var KEY = "maxnits-site-theme";

  // Theme: the exposed print (dark) or the unexposed paper (light).
  function setTheme(t) {
    root.setAttribute("data-theme", t);
    try { localStorage.setItem(KEY, t); } catch (e) {}
    document.querySelectorAll("[data-theme-toggle]").forEach(function (b) {
      b.setAttribute("aria-label", t === "print" ? "Switch to the paper (light) theme" : "Switch to the print (dark) theme");
    });
  }
  document.querySelectorAll("[data-theme-toggle]").forEach(function (b) {
    b.addEventListener("click", function () {
      setTheme(root.getAttribute("data-theme") === "paper" ? "print" : "paper");
    });
  });
  setTheme(root.getAttribute("data-theme") || "print");

  // Copy buttons.
  document.querySelectorAll("[data-copy]").forEach(function (b) {
    b.addEventListener("click", function () {
      var text = b.getAttribute("data-copy");
      var done = function () {
        b.textContent = "Copied";
        b.setAttribute("data-done", "");
        setTimeout(function () { b.textContent = "Copy"; b.removeAttribute("data-done"); }, 1800);
      };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(done, function () { b.textContent = "Select it"; });
      } else {
        var r = document.createRange(), code = b.parentNode.querySelector("code");
        if (code) { r.selectNodeContents(code); var s = getSelection(); s.removeAllRanges(); s.addRange(r); }
        b.textContent = "Press ⌘C";
      }
    });
  });

  // The exposure slider: one value drives the whole page through --exposure.
  var slider = document.querySelector("[data-exposure]");
  if (slider) {
    var readout = document.querySelector("[data-readout]");
    var state = document.querySelector("[data-state]");
    var plate = document.querySelector("[data-plate]");
    var steps = Array.prototype.slice.call(document.querySelectorAll(".strip .step"));
    var apply = function () {
      var v = Number(slider.value) / 100;          // 0..1
      var nits = Math.round(600 + v * 400);
      root.style.setProperty("--exposure", v.toFixed(3));
      readout.textContent = "~" + nits + " nits";
      var on = v > 0;
      root.setAttribute("data-boost", on ? "on" : "off");
      state.textContent = on ? "ON" : "OFF";
      slider.setAttribute("aria-valuetext", on ? "Boost on, about " + nits + " nits" : "Boost off, the 600 nit limit");
      if (plate) plate.setAttribute("aria-label", "A MacBook screen in sunlight at about " + nits + " nits");
      // The test strip exposes with the slider: the step nearest the readout is lit, steps above it stay unexposed.
      var idx = Math.round(v * 4);
      steps.forEach(function (st, i) {
        st.classList.toggle("lit", i === idx);
        st.classList.toggle("under", i > idx);
        var t = st.querySelector(".tag");
        if (i === idx) { if (!t) { t = document.createElement("em"); t.className = "tag"; st.appendChild(t); } t.textContent = on ? "ON" : "OFF"; }
        else if (t) { t.remove(); }
      });
    };
    slider.addEventListener("input", apply);
    apply();
  }

  // Prints develop as they come into view; everything is visible without JS or motion.
  var reduce = (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches) || location.hash === "#still";
  var els = document.querySelectorAll(".develop");
  if (!reduce && "IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } });
    }, { rootMargin: "0px 0px -10% 0px" });
    els.forEach(function (el) { io.observe(el); });
  } else {
    els.forEach(function (el) { el.classList.add("in"); });
  }
})();
