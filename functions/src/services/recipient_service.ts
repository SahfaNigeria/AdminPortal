import {getFirestore} from "firebase-admin/firestore";
import {Recipient} from "../types/notification_types";
import {TargetingMode} from "../config/notification_rules";

function normalized(value: unknown): string {
  return typeof value === "string" ? value.trim().toLowerCase() : "";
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
      targetNationality &&
      normalized(data.country ?? data.countryValue) !== targetNationality
    ) {
      continue;
    }

    recipients.push({
      id: doc.id,
      role: isSuperAdmin ? "super_admin" : "admin",
      country: (data.country ?? data.countryValue ?? null) as string | null,
      isApproved: data.isApproved === true,
    });
  }

  return recipients;
}
