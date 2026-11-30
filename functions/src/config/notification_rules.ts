export type NotificationType =
  | "mother_registration"
  | "health_professional_registration"
  | "health_professional_approval"
  | "admin_approval"
  | "emergency";

export type NotificationCategory =
  | "registration"
  | "approval"
  | "emergency"
  | "administration"
  | "system";

export type NotificationPriority = "low" | "normal" | "high" | "emergency";

export type TargetingMode =
  | "nationality"
  | "global"
  | "super_admin_only";

export interface NotificationRule {
  category: NotificationCategory;
  priority: NotificationPriority;
  targeting: TargetingMode;
}

export const NOTIFICATION_RULES: Record<NotificationType, NotificationRule> = {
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
