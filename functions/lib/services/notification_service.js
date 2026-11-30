"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.createAndDeliverNotification = createAndDeliverNotification;
const firebase_functions_1 = require("firebase-functions");
const notification_rules_1 = require("../config/notification_rules");
const recipient_service_1 = require("./recipient_service");
const notification_storage_service_1 = require("./notification_storage_service");
const push_delivery_service_1 = require("./push_delivery_service");
async function createAndDeliverNotification(type, values) {
    const rule = notification_rules_1.NOTIFICATION_RULES[type];
    const input = {
        ...values,
        type,
        category: rule.category,
        priority: rule.priority,
        targeting: rule.targeting,
    };
    try {
        const recipients = await (0, recipient_service_1.selectRecipients)(rule.targeting, input.targetNationality);
        const created = await (0, notification_storage_service_1.persistNotifications)(input, recipients);
        for (const item of created) {
            await (0, push_delivery_service_1.sendPushForNotification)(item.id, item.recipient.id, input);
        }
    }
    catch (error) {
        firebase_functions_1.logger.error("Notification creation or delivery failed", {
            type,
            eventId: input.eventId,
            error,
        });
    }
}
//# sourceMappingURL=notification_service.js.map