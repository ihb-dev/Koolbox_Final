importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js');

// Firebase Web configuration for the Koolbox project.
firebase.initializeApp({
    apiKey: "AIzaSyCsKFVvJbBIIxwWtgZw2Lr6CqGufhMUY2A",
    authDomain: "koolbox-ae390.firebaseapp.com",
    projectId: "koolbox-ae390",
    storageBucket: "koolbox-ae390.firebasestorage.app",
    messagingSenderId: "799528744697",
    appId: "1:799528744697:web:334291946705f316285428"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {

  const data = payload.data || {};
  const notification = payload.notification || {};

  const title = data.title || notification.title || "Koolbox";
  const body  = data.body  || notification.body  || "";

  self.registration.showNotification(title, {
    body: body,
    icon: '/icons/web-app-manifest-192x192.png',
    data: data
  });

});

self.addEventListener('notificationclick', function(event) {

  event.notification.close();

  const data = event.notification.data || {};
  const params = new URLSearchParams(data).toString();

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true })
    .then(function(clientList) {

      if (clientList.length > 0) {
        return clientList[0].focus();
      }

      return clients.openWindow('/?' + params);
    })
  );
});