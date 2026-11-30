"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getAdminInstallations = getAdminInstallations;
const firestore_1 = require("firebase-admin/firestore");
async function getAdminInstallations(adminId) {
    const snapshot = await (0, firestore_1.getFirestore)()
        .collection("admins")
        .doc(adminId)
        .collection("notification_id")
        .get();
    const installations = [];
    for (const doc of snapshot.docs) {
        const data = doc.data();
        const fcmToken = typeof data.fcmToken === "string"
            ? data.fcmToken.trim()
            : "";
        if (fcmToken &&
            data.adminId === adminId &&
            data.active !== false &&
            data.notificationsEnabled !== false) {
            installations.push({
                fid: typeof data.fid === "string" ? data.fid : doc.id,
                fcmToken,
                adminId,
                active: true,
            });
        }
    }
    return installations;
}
//# sourceMappingURL=installation_service.js.map