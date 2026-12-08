"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.manageAdminCountryAssignments = exports.onEmergencyAssessmentCreated = exports.onAdminApproved = exports.onHealthProfessionalApproved = exports.onHealthProfessionalCreated = exports.onMotherCreated = void 0;
const app_1 = require("firebase-admin/app");
(0, app_1.initializeApp)();
var mother_triggers_1 = require("./triggers/mother_triggers");
Object.defineProperty(exports, "onMotherCreated", { enumerable: true, get: function () { return mother_triggers_1.onMotherCreated; } });
var health_professional_triggers_1 = require("./triggers/health_professional_triggers");
Object.defineProperty(exports, "onHealthProfessionalCreated", { enumerable: true, get: function () { return health_professional_triggers_1.onHealthProfessionalCreated; } });
Object.defineProperty(exports, "onHealthProfessionalApproved", { enumerable: true, get: function () { return health_professional_triggers_1.onHealthProfessionalApproved; } });
var admin_triggers_1 = require("./triggers/admin_triggers");
Object.defineProperty(exports, "onAdminApproved", { enumerable: true, get: function () { return admin_triggers_1.onAdminApproved; } });
var emergency_triggers_1 = require("./triggers/emergency_triggers");
Object.defineProperty(exports, "onEmergencyAssessmentCreated", { enumerable: true, get: function () { return emergency_triggers_1.onEmergencyAssessmentCreated; } });
var admin_country_assignments_1 = require("./callables/admin_country_assignments");
Object.defineProperty(exports, "manageAdminCountryAssignments", { enumerable: true, get: function () { return admin_country_assignments_1.manageAdminCountryAssignments; } });
//# sourceMappingURL=index.js.map