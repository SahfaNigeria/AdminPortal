import {onDocumentCreated} from "firebase-functions/v2/firestore";
import {createAndDeliverNotification} from "../services/notification_service";

export const onEmergencyAssessmentCreated = onDocumentCreated(
  "emergency_assessments/{assessmentId}",
  async (event) => {
    const data = event.data?.data();
    if (!data || data.isEmergency !== true) return;

    await createAndDeliverNotification("emergency", {
      eventId: `emergency_create:${event.params.assessmentId}`,
      title: "EMERGENCY ALERT",
      body: "An emergency notification has been issued. Immediate attention is required.",
      targetNationality: null,
      referenceId: event.params.assessmentId,
      referenceCollection: "emergency_assessments",
      navigationDestination: "/admin/emergencies",
    });
  },
);
