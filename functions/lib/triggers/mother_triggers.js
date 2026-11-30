"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onMotherCreated = void 0;
const firestore_1 = require("firebase-functions/v2/firestore");
const notification_service_1 = require("../services/notification_service");
exports.onMotherCreated = (0, firestore_1.onDocumentCreated)("New Mothers/{motherId}", async (event) => {
    const data = event.data?.data();
    if (!data)
        return;
    const nationality = typeof data.countryValue === "string"
        ? data.countryValue.trim()
        : typeof data.country === "string"
            ? data.country.trim()
            : null;
    await (0, notification_service_1.createAndDeliverNotification)("mother_registration", {
        eventId: `mother_create:${event.params.motherId}`,
        title: "New Account Registration",
        body: "A new mother has registered on JamboMama.",
        targetNationality: nationality,
        referenceId: event.params.motherId,
        referenceCollection: "New Mothers",
        navigationDestination: "/admin/users",
    });
});
//# sourceMappingURL=mother_triggers.js.map