"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onEmergencyAssessmentCreated = void 0;
const firestore_1 = require("firebase-functions/v2/firestore");
const notification_service_1 = require("../services/notification_service");
exports.onEmergencyAssessmentCreated = (0, firestore_1.onDocumentCreated)("emergency_assessments/{assessmentId}", async (event) => {
    const data = event.data?.data();
    if (!data || data.isEmergency !== true)
        return;
    await (0, notification_service_1.createAndDeliverNotification)("emergency", {
        eventId: `emergency_create:${event.params.assessmentId}`,
        title: "EMERGENCY ALERT",
        body: "An emergency notification has been issued. Immediate attention is required.",
        targetNationality: null,
        referenceId: event.params.assessmentId,
        referenceCollection: "emergency_assessments",
        navigationDestination: "/admin/emergencies",
    });
});
//# sourceMappingURL=emergency_triggers.js.map