import {initializeApp} from "firebase-admin/app";

initializeApp();

export {onMotherCreated} from "./triggers/mother_triggers";
export {
  onHealthProfessionalCreated,
  onHealthProfessionalApproved,
} from "./triggers/health_professional_triggers";
export {onAdminApproved} from "./triggers/admin_triggers";
export {onEmergencyAssessmentCreated} from "./triggers/emergency_triggers";
export {manageAdminCountryAssignments} from "./callables/admin_country_assignments";
