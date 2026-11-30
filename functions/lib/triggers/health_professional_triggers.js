"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onHealthProfessionalApproved = exports.onHealthProfessionalCreated = void 0;
const firestore_1 = require("firebase-functions/v2/firestore");
const notification_service_1 = require("../services/notification_service");
function nationalityFrom(data) {
    if (typeof data.countryValue === "string" && data.countryValue.trim()) {
        return data.countryValue.trim();
    }
    if (typeof data.country === "string" && data.country.trim()) {
        return data.country.trim();
    }
    return null;
}
exports.onHealthProfessionalCreated = (0, firestore_1.onDocumentCreated)("Health Professionals/{professionalId}", async (event) => {
    const data = event.data?.data();
    if (!data)
        return;
    await (0, notification_service_1.createAndDeliverNotification)("health_professional_registration", {
        eventId: `hp_create:${event.params.professionalId}`,
        title: "New Health Professional Registration",
        body: "A new health professional has registered on JamboMama.",
        targetNationality: nationalityFrom(data),
        referenceId: event.params.professionalId,
        referenceCollection: "Health Professionals",
        navigationDestination: "/admin/users",
    });
});
exports.onHealthProfessionalApproved = (0, firestore_1.onDocumentUpdated)("Health Professionals/{professionalId}", async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after)
        return;
    const wasApproved = before.approved === true;
    const isApproved = after.approved === true;
    if (wasApproved || !isApproved)
        return;
    await (0, notification_service_1.createAndDeliverNotification)("health_professional_approval", {
        eventId: `hp_approve:${event.params.professionalId}`,
        title: "Health Professional Approved",
        body: "A health professional has been approved successfully.",
        targetNationality: nationalityFrom(after),
        referenceId: event.params.professionalId,
        referenceCollection: "Health Professionals",
        navigationDestination: "/admin/users",
    });
});
//# sourceMappingURL=health_professional_triggers.js.map