import {getFirestore} from "firebase-admin/firestore";
import {Recipient} from "../types/notification_types";
import {TargetingMode} from "../config/notification_rules";

function normalized(value: unknown): string {
  if (typeof value !== "string") return "";
  const withoutFlag = value
    .replace(/[\u{1F1E6}-\u{1F1FF}]{2}/gu, "")
    .trim();
  return withoutFlag.replace(/\s+/g, " ").toLowerCase();
}

function accessibleCountries(data: Record<string, unknown>): string[] {
  const assignments = Array.isArray(data.assignedCountries)
    ? data.assignedCountries
      .filter((value): value is string => typeof value === "string")
      .map(normalized)
      .filter((value) => value.length > 0)
    : [];

  if (assignments.length > 0) {
    return [...new Set(assignments)];
  }

  const registrationCountry =
    typeof data.country === "string"
      ? normalized(data.country)
      : typeof data.countryValue === "string"
        ? normalized(data.countryValue)
        : "";

  return registrationCountry ? [registrationCountry] : [];
}

export async function selectRecipients(
  targeting: TargetingMode,
  nationality: string | null = null,
): Promise<Recipient[]> {
  const snapshot = await getFirestore()
    .collection("admins")
    .where("isApproved", "==", true)
    .get();

  const targetNationality = normalized(nationality);
  const recipients: Recipient[] = [];

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const accountType = normalized(data.accountType);
    const isSuperAdmin =
      accountType === "super_admin" ||
      accountType === "superadmin" ||
      data.isSuperAdmin === true;

    if (targeting === "super_admin_only" && !isSuperAdmin) continue;
    if (
      targeting === "nationality" &&
      !isSuperAdmin &&
      targetNationality
    ) {
      if (!accessibleCountries(data).includes(targetNationality)) continue;
    }

    recipients.push({
      id: doc.id,
      role: isSuperAdmin ? "super_admin" : "admin",
      country: (data.country ?? data.countryValue ?? null) as string | null,
      assignedCountries: accessibleCountries(data),
      isApproved: data.isApproved === true,
    });
  }

  return recipients;
}
