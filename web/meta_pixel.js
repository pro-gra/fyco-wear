/* FYCO Meta Pixel bootstrap.
 * Kept in a same-origin file so it can run when inline scripts are restricted.
 */
(function (window, document) {
  'use strict';

  if (typeof window.fbq === 'function') return;

  var n = window.fbq = function () {
    if (n.callMethod) {
      n.callMethod.apply(n, arguments);
    } else {
      n.queue.push(arguments);
    }
  };

  if (!window._fbq) window._fbq = n;
  n.push = n;
  n.loaded = true;
  n.version = '2.0';
  n.queue = [];

  var script = document.createElement('script');
  script.async = true;
  script.src = 'https://connect.facebook.net/en_US/fbevents.js';
  script.onerror = function () {
    console.error('[FYCO Meta Pixel] Could not load fbevents.js. Check browser blocking or network restrictions.');
  };

  var firstScript = document.getElementsByTagName('script')[0];
  firstScript.parentNode.insertBefore(script, firstScript);

  window.fbq('init', '1595105345684397');
  window.fbq('track', 'PageView');

  // Flutter Web bridge for route and commerce events.
  window.fycoMetaTrack = function (eventName, parameters, eventId) {
    if (typeof window.fbq !== 'function') return;
    if (eventId) {
      window.fbq('track', eventName, parameters || {}, { eventID: eventId });
    } else if (parameters) {
      window.fbq('track', eventName, parameters);
    } else {
      window.fbq('track', eventName);
    }
  };
})(window, document);
