// Hands over from the HTML splash to Flutter once it renders its first frame.
// External (not inline) so the Content-Security-Policy can forbid inline scripts.
window.addEventListener('flutter-first-frame', function () {
  var splash = document.getElementById('app-splash');
  if (!splash) return;
  // Clicks go to the real page straight away...
  splash.classList.add('app-splash-done');
  // ...but the preview stays until the hero's own entrance (AppMotion) has
  // played underneath, so the headline never blinks out and back in.
  setTimeout(function () {
    splash.classList.add('app-splash-hidden');
    setTimeout(function () { splash.remove(); }, 400);
  }, 700);
});
