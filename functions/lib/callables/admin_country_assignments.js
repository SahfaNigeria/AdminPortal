"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.manageAdminCountryAssignments = void 0;
const firestore_1 = require("firebase-admin/firestore");
const https_1 = require("firebase-functions/v2/https");
function normalizedCountry(value) {
    if (typeof value !== "string")
        return "";
    return value
        .replace(/[\u{1F1E6}-\u{1F1FF}]{2}/gu, "")
        .trim()
        .replace(/\s+/g, " ");
}
exports.manageAdminCountryAssignments = (0, https_1.onCall)({ region: "us-central1" }, async (request) => {
    const callerId = request.auth?.uid;
    if (!callerId) {
        throw new https_1.HttpsError("unauthenticated", "Authentication required.");
    }
    const db = (0, firestore_1.getFirestore)();
    const callerSnapshot = await db.collection("admins").doc(callerId).get();
    const caller = callerSnapshot.data();
    const callerAccountType = typeof caller?.accountType === "string"
        ? caller.accountType.trim().toLowerCase()
        : "";
    if (!callerSnapshot.exists ||
        caller?.isApproved !== true ||
        (callerAccountType !== "super_admin" &&
            callerAccountType !== "superadmin")) {
        throw new https_1.HttpsError("permission-denied", "Only an approved Super Admin can assign countries.");
    }
    const targetAdminId = typeof request.data?.targetAdminId === "string"
        ? request.data.targetAdminId.trim()
        : "";
    if (!targetAdminId) {
        throw new https_1.HttpsError("invalid-argument", "A target admin is required.");
    }
    if (targetAdminId === callerId) {
        throw new https_1.HttpsError("failed-precondition", "You cannot modify country assignments for your own account.");
    }
    if (!Array.isArray(request.data?.assignedCountries)) {
        throw new https_1.HttpsError("invalid-argument", "assignedCountries must be an array.");
    }
    const assignedCountries = [];
    const seen = new Set();
    for (const value of request.data.assignedCountries) {
        const country = normalizedCountry(value);
        const key = country.toLowerCase();
        if (!country || seen.has(key))
            continue;
        seen.add(key);
        assignedCountries.push(country);
    }
    const targetSnapshot = await db.collection("admins").doc(targetAdminId).get();
    if (!targetSnapshot.exists) {
        throw new https_1.HttpsError("not-found", "The target admin was not found.");
    }
    const target = targetSnapshot.data();
    const targetAccountType = typeof target?.accountType === "string"
        ? target.accountType.trim().toLowerCase()
        : "";
    if (targetAccountType === "super_admin" ||
        targetAccountType === "superadmin") {
        throw new https_1.HttpsError("failed-precondition", "Super Admins do not use country assignments.");
    }
    await db.collection("admins").doc(targetAdminId).update({
        assignedCountries,
        updatedAt: firestore_1.FieldValue.serverTimestamp(),
    });
    return {
        targetAdminId,
        assignedCountries,
    };
});
//# sourceMappingURL=admin_country_assignments.js.map