import {
  NotificationCategory,
  NotificationPriority,
  NotificationType,
  TargetingMode,
} from "../config/notification_rules";

export interface Recipient {
  id: string;
  role: "admin" | "super_admin";
  country: string | null;
  assignedCountries: string[];
  isApproved: boolean;
}

export interface NotificationInput {
  eventId: string;
  type: NotificationType;
  category: NotificationCategory;
  priority: NotificationPriority;
  targeting: TargetingMode;
  title: string;
  body: string;
  targetNationality: string | null;
  referenceId: string;
  referenceCollection: string;
  navigationDestination: string;
  eventCreatedAt?: Date;
}
