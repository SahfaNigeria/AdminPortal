"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.sendPushForNotification = sendPushForNotification;
const app_1 = require("firebase-admin/app");
const firestore_1 = require("firebase-admin/firestore");
const messaging_1 = require("firebase-admin/messaging");
const installation_service_1 = require("./installation_service");
async function sendPushForNotification(notificationId, recipientId, input) {
    if ((0, app_1.getApps)().length === 0)
        (0, app_1.initializeApp)();
    const installations = await (0, installation_service_1.getAdminInstallations)(recipientId);
    const db = (0, firestore_1.getFirestore)();
    const notificationRef = db.collection("admin_notification").doc(notificationId);
    if (installations.length === 0) {
        await notificationRef.set({
            deliveryStatus: "no_installation",
            deliveryError: "No active FCM delivery address is registered",
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        }, { merge: true });
        return;
    }
    const tokens = [...new Set(installations.map((item) => item.fcmToken))];
    const urgent = input.priority === "emergency";
    const payload = {
        notification: {
            title: input.title,
            body: input.body,
        },
        data: {
            notificationId,
            notificationType: input.type,
            notificationCategory: input.category,
            priority: input.priority,
            referenceCollection: input.referenceCollection,
            referenceId: input.referenceId,
            navigationDestination: input.navigationDestination,
        },
        webpush: {
            headers: {
                Urgency: urgent ? "high" : "normal",
            },
            notification: {
                title: input.title,
                body: input.body,
                icon: "/icons/Icon-192.png",
                tag: notificationId,
                requireInteraction: urgent,
                data: {
                    notificationId,
                    notificationType: input.type,
                    notificationCategory: input.category,
                    priority: input.priority,
                    referenceCollection: input.referenceCollection,
                    referenceId: input.referenceId,
                    navigationDestination: input.navigationDestination,
                },
            },
            fcmOptions: {
                link: input.navigationDestination,
            },
        },
    };
    const response = await (0, messaging_1.getMessaging)().sendEachForMulticast({
        tokens,
        notification: payload.notification,
        data: payload.data,
        webpush: payload.webpush,
    });
    let deliveryError = null;
    for (let index = 0; index < response.responses.length; index++) {
        const result = response.responses[index];
        if (result.success)
            continue;
        const code = result.error?.code ?? "unknown";
        deliveryError = deliveryError
            ? `${deliveryError}; ${code}`
            : code;
        if (code.includes("registration-token-not-registered") ||
            code.includes("invalid-registration-token")) {
            const token = tokens[index];
            const invalid = await (0, firestore_1.getFirestore)()
                .collectionGroup("notification_id")
                .where("fcmToken", "==", token)
                .get();
            const batch = db.batch();
            invalid.forEach((doc) => {
                batch.update(doc.ref, {
                    active: false,
                    invalidReason: code,
                    updatedAt: firestore_1.FieldValue.serverTimestamp(),
                });
            });
            await batch.commit();
        }
    }
    await notificationRef.set({
        deliveryStatus: response.failureCount === 0 ? "delivered" : "partial_failure",
        deliveryError,
        deliveredAt: response.failureCount === 0
            ? firestore_1.FieldValue.serverTimestamp()
            : null,
        deliverySuccessCount: response.successCount,
        deliveryFailureCount: response.failureCount,
        updatedAt: firestore_1.FieldValue.serverTimestamp(),
    }, { merge: true });
}
//# sourceMappingURL=push_delivery_service.js.map