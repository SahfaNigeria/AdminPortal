"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onAdminApproved = void 0;
const firestore_1 = require("firebase-functions/v2/firestore");
const notification_service_1 = require("../services/notification_service");
exports.onAdminApproved = (0, firestore_1.onDocumentUpdated)("admins/{adminId}", async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after)
        return;
    const wasApproved = before.isApproved === true;
    const isApproved = after.isApproved === true;
    if (wasApproved || !isApproved)
        return;
    await (0, notification_service_1.createAndDeliverNotification)("admin_approval", {
        eventId: `admin_approve:${event.params.adminId}`,
        title: "New Admin Approved",
        body: "A new administrator has been approved and can now access the admin portal.",
        targetNationality: null,
        referenceId: event.params.adminId,
        referenceCollection: "admins",
        navigationDestination: "/admin/users",
    });
});
//# sourceMappingURL=admin_triggers.js.map