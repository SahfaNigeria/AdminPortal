import {getFirestore} from "firebase-admin/firestore";

export interface Installation {
  fid: string;
  fcmToken: string;
  adminId: string;
  active: boolean;
}

export async function getAdminInstallations(
  adminId: string,
): Promise<Installation[]> {
  const snapshot = await getFirestore()
    .collection("admins")
    .doc(adminId)
    .collection("notification_id")
    .get();

  const installations: Installation[] = [];
  for (const doc of snapshot.docs) {
    const data = doc.data();
    const fcmToken =
      typeof data.fcmToken === "string"
        ? data.fcmToken.trim()
        : "";
    if (
      fcmToken &&
      data.adminId === adminId &&
      data.active !== false &&
      data.notificationsEnabled !== false
    ) {
      installations.push({
        fid: typeof data.fid === "string" ? data.fid : doc.id,
        fcmToken,
        adminId,
        active: true,
      });
    }
  }
  return installations;
}
