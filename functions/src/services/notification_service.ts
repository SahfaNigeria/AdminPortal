import {logger} from "firebase-functions";
import {NOTIFICATION_RULES, NotificationType} from "../config/notification_rules";
import {NotificationInput} from "../types/notification_types";
import {selectRecipients} from "./recipient_service";
import {persistNotifications} from "./notification_storage_service";
import {sendPushForNotification} from "./push_delivery_service";

export async function createAndDeliverNotification(
  type: NotificationType,
  values: Omit<NotificationInput, "type" | "category" | "priority" | "targeting">,
): Promise<void> {
  const rule = NOTIFICATION_RULES[type];
  const input: NotificationInput = {
    ...values,
    type,
    category: rule.category,
    priority: rule.priority,
    targeting: rule.targeting,
  };

  try {
    const recipients = await selectRecipients(
      rule.targeting,
      input.targetNationality,
    );
    const created = await persistNotifications(input, recipients);

    for (const item of created) {
      await sendPushForNotification(
        item.id,
        item.recipient.id,
        input,
      );
    }
  } catch (error) {
    logger.error("Notification creation or delivery failed", {
      type,
      eventId: input.eventId,
      error,
    });
  }
}
