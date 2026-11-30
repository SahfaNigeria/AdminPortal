import {
  onDocumentCreated,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import {createAndDeliverNotification} from "../services/notification_service";

function nationalityFrom(data: FirebaseFirestore.DocumentData): string | null {
  if (typeof data.countryValue === "string" && data.countryValue.trim()) {
    return data.countryValue.trim();
  }
  if (typeof data.country === "string" && data.country.trim()) {
    return data.country.trim();
  }
  return null;
}

export const onHealthProfessionalCreated = onDocumentCreated(
  "Health Professionals/{professionalId}",
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    await createAndDeliverNotification(
      "health_professional_registration",
      {
        eventId: `hp_create:${event.params.professionalId}`,
        title: "New Health Professional Registration",
        body: "A new health professional has registered on JamboMama.",
        targetNationality: nationalityFrom(data),
        referenceId: event.params.professionalId,
        referenceCollection: "Health Professionals",
        navigationDestination: "/admin/users",
      },
    );
  },
);

export const onHealthProfessionalApproved = onDocumentUpdated(
  "Health Professionals/{professionalId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const wasApproved = before.approved === true;
    const isApproved = after.approved === true;
    if (wasApproved || !isApproved) return;

    await createAndDeliverNotification("health_professional_approval", {
      eventId: `hp_approve:${event.params.professionalId}`,
      title: "Health Professional Approved",
      body: "A health professional has been approved successfully.",
      targetNationality: nationalityFrom(after),
      referenceId: event.params.professionalId,
      referenceCollection: "Health Professionals",
      navigationDestination: "/admin/users",
    });
  },
);
