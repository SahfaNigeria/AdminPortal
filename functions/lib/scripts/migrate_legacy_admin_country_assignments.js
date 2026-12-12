"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const app_1 = require("firebase-admin/app");
const firestore_1 = require("firebase-admin/firestore");
const pageSize = 250;
function parseLegacyAssignments(value) {
    const values = Array.isArray(value)
        ? value
        : typeof value === "string"
            ? [value]
            : [];
    const result = [];
    const seen = new Set();
    for (const value of values) {
        if (typeof value !== "string")
            continue;
        const country = value
            .replace(/[\u{1F1E6}-\u{1F1FF}]/gu, "")
            .trim()
            .replace(/\s+/g, " ");
        const key = country.toLowerCase();
        if (!country || seen.has(key))
            continue;
        seen.add(key);
        result.push(country);
    }
    return result;
}
async function migrateLegacyAdminCountryAssignments() {
    const projectIdArgument = process.argv.find((arg) => arg.startsWith("--project-id="));
    const projectId = projectIdArgument?.slice("--project-id=".length) ||
        process.env.GOOGLE_CLOUD_PROJECT;
    if (!projectId) {
        throw new Error("Provide --project-id=<project-id> or set GOOGLE_CLOUD_PROJECT.");
    }
    if ((0, app_1.getApps)().length === 0)
        (0, app_1.initializeApp)({ projectId });
    const db = (0, firestore_1.getFirestore)();
    const applyChanges = process.argv.includes("--apply");
    let cursor;
    let scanned = 0;
    let eligible = 0;
    let migratedCount = 0;
    while (true) {
        let query = db
            .collection("admins")
            .orderBy(firestore_1.FieldPath.documentId())
            .limit(pageSize);
        if (cursor)
            query = query.startAfter(cursor);
        const snapshot = await query.get();
        if (snapshot.empty)
            break;
        for (const document of snapshot.docs) {
            scanned++;
            const data = document.data();
            if (Array.isArray(data.assignedCountries))
                continue;
            const assignedCountries = parseLegacyAssignments(data.assignedCountry);
            if (assignedCountries.length === 0)
                continue;
            eligible++;
            if (!applyChanges)
                continue;
            const migrated = await db.runTransaction(async (transaction) => {
                const current = await transaction.get(document.ref);
                const currentData = current.data();
                if (!currentData || Array.isArray(currentData.assignedCountries)) {
                    return false;
                }
                const currentAssignments = parseLegacyAssignments(currentData.assignedCountry);
                if (currentAssignments.length === 0)
                    return false;
                transaction.update(document.ref, {
                    assignedCountries: currentAssignments,
                });
                return true;
            });
            if (migrated)
                migratedCount++;
        }
        cursor = snapshot.docs[snapshot.docs.length - 1];
        if (snapshot.size < pageSize)
            break;
    }
    console.info(`${applyChanges ? "Applied" : "Dry run"}: scanned ${scanned} admin documents; ` +
        `${applyChanges ? migratedCount : eligible} legacy assignment lists ` +
        `${applyChanges ? "migrated" : "eligible"} ` +
        `in project ${projectId}.`);
}
migrateLegacyAdminCountryAssignments().catch((error) => {
    console.error("Legacy admin country assignment migration failed.", error);
    process.exitCode = 1;
});
//# sourceMappingURL=migrate_legacy_admin_country_assignments.js.map