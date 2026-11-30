import {getFirestore, FieldValue} from "firebase-admin/firestore";
import {createHash} from "node:crypto";
import {NotificationInput, Recipient} from "../types/notification_types";

function deterministicId(input: NotificationInput, recipientId: string): string {
  const hash = createHash("sha256")
    .update(`${input.eventId}:${recipientId}`)
    .digest("hex");
  return hash;
}

export async function persistNotifications(
  input: NotificationInput,
  recipients: Recipient[],
): Promise<Array<{id: string; recipient: Recipient}>> {
  const db = getFirestore();
  const created: Array<{id: string; recipient: Recipient}> = [];
  let batch = db.batch();
  let operationCount = 0;

  for (const recipient of recipients) {
    const id = deterministicId(input, recipient.id);
    const ref = db.collection("admin_notification").doc(id);
    const existing = await ref.get();
    if (existing.exists) continue;

    batch.set(ref, {
      title: input.title,
      body: input.body,
      type: input.type,
      category: input.category,
      priority: input.priority,
      recipientId: recipient.id,
      recipientRole: recipient.role,
      targetNationality: input.targetNationality,
      referenceId: input.referenceId,
      referenceCollection: input.referenceCollection,
      navigationDestination: input.navigationDestination,
      isRead: false,
      readAt: null,
      createdAt: FieldValue.serverTimestamp(),
      deliveryStatus: "pending",
      deliveryError: null,
      notificationData: {
        notificationId: id,
        notificationType: input.type,
        notificationCategory: input.category,
        priority: input.priority,
        referenceCollection: input.referenceCollection,
        referenceId: input.referenceId,
        navigationDestination: input.navigationDestination,
      },
    });
    created.push({id, recipient});
    operationCount++;

    if (operationCount === 400) {
      await batch.commit();
      batch = db.batch();
      operationCount = 0;
    }
  }

  if (operationCount > 0) await batch.commit();
  return created;
}
