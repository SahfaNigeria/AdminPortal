"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.NOTIFICATION_RULES = void 0;
exports.NOTIFICATION_RULES = {
    mother_registration: {
        category: "registration",
        priority: "normal",
        targeting: "nationality",
    },
    health_professional_registration: {
        category: "registration",
        priority: "normal",
        targeting: "nationality",
    },
    health_professional_approval: {
        category: "approval",
        priority: "high",
        targeting: "nationality",
    },
    admin_approval: {
        category: "approval",
        priority: "high",
        targeting: "super_admin_only",
    },
    emergency: {
        category: "emergency",
        priority: "emergency",
        targeting: "global",
    },
};
//# sourceMappingURL=notification_rules.js.map