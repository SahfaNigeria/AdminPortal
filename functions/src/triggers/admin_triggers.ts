import {onDocumentUpdated} from "firebase-functions/v2/firestore";
import {createAndDeliverNotification} from "../services/notification_service";

export const onAdminApproved = onDocumentUpdated(
  "admins/{adminId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const wasApproved = before.isApproved === true;
    const isApproved = after.isApproved === true;
    if (wasApproved || !isApproved) return;

    await createAndDeliverNotification("admin_approval", {
      eventId: `admin_approve:${event.params.adminId}`,
      title: "New Admin Approved",
      body: "A new administrator has been approved and can now access the admin portal.",
      targetNationality: null,
      referenceId: event.params.adminId,
      referenceCollection: "admins",
      navigationDestination: "/admin/users",
    });
  },
);
