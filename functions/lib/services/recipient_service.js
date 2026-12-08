"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.selectRecipients = selectRecipients;
const firestore_1 = require("firebase-admin/firestore");
function normalized(value) {
    if (typeof value !== "string")
        return "";
    const withoutFlag = value
        .replace(/[\u{1F1E6}-\u{1F1FF}]{2}/gu, "")
        .trim();
    return withoutFlag.replace(/\s+/g, " ").toLowerCase();
}
function accessibleCountries(data) {
    const assignments = Array.isArray(data.assignedCountries)
        ? data.assignedCountries
            .filter((value) => typeof value === "string")
            .map(normalized)
            .filter((value) => value.length > 0)
        : [];
    if (assignments.length > 0) {
        return [...new Set(assignments)];
    }
    const registrationCountry = typeof data.country === "string"
        ? normalized(data.country)
        : typeof data.countryValue === "string"
            ? normalized(data.countryValue)
            : "";
    return registrationCountry ? [registrationCountry] : [];
}
async function selectRecipients(targeting, nationality = null) {
    const snapshot = await (0, firestore_1.getFirestore)()
        .collection("admins")
        .where("isApproved", "==", true)
        .get();
    const targetNationality = normalized(nationality);
    const recipients = [];
    for (const doc of snapshot.docs) {
        const data = doc.data();
        const accountType = normalized(data.accountType);
        const isSuperAdmin = accountType === "super_admin" ||
            accountType === "superadmin" ||
            data.isSuperAdmin === true;
        if (targeting === "super_admin_only" && !isSuperAdmin)
            continue;
        if (targeting === "nationality" &&
            !isSuperAdmin &&
            targetNationality) {
            if (!accessibleCountries(data).includes(targetNationality))
                continue;
        }
        recipients.push({
            id: doc.id,
            role: isSuperAdmin ? "super_admin" : "admin",
            country: (data.country ?? data.countryValue ?? null),
            assignedCountries: accessibleCountries(data),
            isApproved: data.isApproved === true,
        });
    }
    return recipients;
}
//# sourceMappingURL=recipient_service.js.map