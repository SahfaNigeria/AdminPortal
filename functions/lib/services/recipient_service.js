"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.selectRecipients = selectRecipients;
const firestore_1 = require("firebase-admin/firestore");
function normalized(value) {
    return typeof value === "string" ? value.trim().toLowerCase() : "";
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
            targetNationality &&
            normalized(data.country ?? data.countryValue) !== targetNationality) {
            continue;
        }
        recipients.push({
            id: doc.id,
            role: isSuperAdmin ? "super_admin" : "admin",
            country: (data.country ?? data.countryValue ?? null),
            isApproved: data.isApproved === true,
        });
    }
    return recipients;
}
//# sourceMappingURL=recipient_service.js.map