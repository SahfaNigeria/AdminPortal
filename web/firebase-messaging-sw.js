importScripts(
  "https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js"
);
importScripts(
  "https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js"
);

firebase.initializeApp({
  apiKey: "AIzaSyCuDuhEt1hGwmKF6z8f4To8Xi4mC9guTqE",
  authDomain: "jambo-mama-nigeria.firebaseapp.com",
  projectId: "jambo-mama-nigeria",
  storageBucket: "jambo-mama-nigeria.appspot.com",
  messagingSenderId: "501778526252",
  appId: "1:501778526252:web:26735b3c7b9f244c4ea189",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("Background notification received:", payload);
  if (payload.notification) return;

  const data = payload.data || {};
  const title = data.title || "SmartMama Notification";
  const options = {
    body: data.body || "",
    icon: "/icons/Icon-192.png",
    badge: "/icons/Icon-192.png",
    tag: data.notificationId || undefined,
    requireInteraction: data.priority === "emergency",
    data: data,
  };

  return self.registration.showNotification(title, options);
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const data = event.notification.data || {};
  const destination = data.navigationDestination || "/admin/analytics";

  event.waitUntil(
    clients.matchAll({type: "window", includeUncontrolled: true}).then((windowClients) => {
      for (const client of windowClients) {
        if (client.url && "focus" in client) {
          client.focus();
          if ("navigate" in client) {
            client.navigate(destination);
          }
          return;
        }
      }
      return clients.openWindow(destination);
    })
  );
});