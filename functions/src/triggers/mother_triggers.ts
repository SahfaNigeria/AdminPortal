import {onDocumentCreated} from "firebase-functions/v2/firestore";
import {createAndDeliverNotification} from "../services/notification_service";

export const onMotherCreated = onDocumentCreated(
  "New Mothers/{motherId}",
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const nationality =
      typeof data.countryValue === "string"
        ? data.countryValue.trim()
        : typeof data.country === "string"
          ? data.country.trim()
          : null;

    await createAndDeliverNotification("mother_registration", {
      eventId: `mother_create:${event.params.motherId}`,
      title: "New Account Registration",
      body: "A new mother has registered on JamboMama.",
      targetNationality: nationality,
      referenceId: event.params.motherId,
      referenceCollection: "New Mothers",
      navigationDestination: "/admin/users",
    });
  },
);
