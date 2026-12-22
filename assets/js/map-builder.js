(function () {
  "use strict";

  var frame = document.getElementById("arena-builder");
  if (!frame) {
    return;
  }

  // The builder posts "lta-quit" when Quit is pressed while embedded.
  // Only the same-origin builder frame on this page can trigger it.
  window.addEventListener("message", function (event) {
    if (event.origin !== window.location.origin) {
      return;
    }
    if (event.source !== frame.contentWindow) {
      return;
    }
    if (event.data !== "lta-quit") {
      return;
    }
    window.location.assign("index.html");
  });
})();
