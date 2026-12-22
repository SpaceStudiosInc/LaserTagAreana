(function () {
  "use strict";

  var header = document.querySelector(".site-header");
  var toggle = document.querySelector(".nav-toggle");
  var nav = document.getElementById("site-nav");
  if (!header || !toggle || !nav) {
    return;
  }

  header.setAttribute("data-nav", "ready");
  markCurrentPage();

  toggle.addEventListener("click", function () {
    setOpen(toggle.getAttribute("aria-expanded") !== "true");
  });

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && toggle.getAttribute("aria-expanded") === "true") {
      setOpen(false);
      toggle.focus();
    }
  });

  function setOpen(open) {
    toggle.setAttribute("aria-expanded", String(open));
    header.setAttribute("data-open", String(open));
  }

  function markCurrentPage() {
    var here = window.location.pathname.split("/").pop() || "index.html";
    nav.querySelectorAll("a").forEach(function (link) {
      if (link.getAttribute("href") === here) {
        link.setAttribute("aria-current", "page");
      }
    });
  }
})();
