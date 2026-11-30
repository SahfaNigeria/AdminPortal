"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.persistNotifications = persistNotifications;
const firestore_1 = require("firebase-admin/firestore");
const node_crypto_1 = require("node:crypto");
function deterministicId(input, recipientId) {
    const hash = (0, node_crypto_1.createHash)("sha256")
        .update(`${input.eventId}:${recipientId}`)
        .digest("hex");
    return hash;
}
async function persistNotifications(input, recipients) {
    const db = (0, firestore_1.getFirestore)();
    const created = [];
    let batch = db.batch();
    let operationCount = 0;
    for (const recipient of recipients) {
        const id = deterministicId(input, recipient.id);
        const ref = db.collection("admin_notification").doc(id);
        const existing = await ref.get();
        if (existing.exists)
            continue;
        batch.set(ref, {
            title: input.title,
            body: input.body,
            type: input.type,
            category: input.category,
            priority: input.priority,
            recipientId: recipient.id,
            recipientRole: recipient.role,
            targetNationality: input.targetNationality,
            referenceId: input.referenceId,
            referenceCollection: input.referenceCollection,
            navigationDestination: input.navigationDestination,
            isRead: false,
            readAt: null,
            createdAt: firestore_1.FieldValue.serverTimestamp(),
            deliveryStatus: "pending",
            deliveryError: null,
            notificationData: {
                notificationId: id,
                notificationType: input.type,
                notificationCategory: input.category,
                priority: input.priority,
                referenceCollection: input.referenceCollection,
                referenceId: input.referenceId,
                navigationDestination: input.navigationDestination,
            },
        });
        created.push({ id, recipient });
        operationCount++;
        if (operationCount === 400) {
            await batch.commit();
            batch = db.batch();
            operationCount = 0;
        }
    }
    if (operationCount > 0)
        await batch.commit();
    return created;
}
//# sourceMappingURL=notification_storage_service.js.map