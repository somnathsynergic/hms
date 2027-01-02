/** Values used on more than one screen, or likely to change. Colours and fonts are in app/globals.css.
 *  "backend" marks a value the API also knows: change app/config/constants.py (and maybe schema.sql) with it. */

export const PAGE_SIZE = 10;
export const PAGE_SIZES = [10, 25, 50, 100];
export const BED_BOARD_REFRESH_MS = 30_000;
export const LIVE_REFRESH_MS = 15_000; // OPD live lists, while the tab is visible
export const DOCTOR_CHIPS_MAX = 6; // more doctors than this are offered as a list

// ---- choices
export const PAYER_TYPES = ["Ayushman Bharat", "Medical insurance", "Direct cash"]; // backend: PAYER_TYPES
export const WARD_TYPES = ["ITU", "General", "Executive"]; // backend: WARD_TYPES
export const CONTROLLED_SCHEDULES = ["H1", "X", "Narcotic"]; // backend: CONTROLLED_SCHEDULES
export const ACTIVE_STATUSES = ["Active", "Inactive"]; // backend: ACTIVE_STATUSES

// ---- status badges (status names: backend, mostly written in its SQL and schema.sql)
export type Tone = "green" | "red" | "amber" | "slate" | "blue";
export const ADMISSION_TONE: Record<string, Tone> = { Admitted: "green", Discharged: "slate", Cancelled: "amber" };
export const EQUIPMENT_TONE: Record<string, Tone> = { Available: "green", "In use": "blue", "Under repair": "amber" };
export const REQUISITION_TONE: Record<string, Tone> = { Raised: "amber", "Part sent": "amber", Sent: "blue", Received: "green", Rejected: "red", Cancelled: "slate" };
export const DAMAGE_TONE: Record<string, Tone> = { Approved: "green", Pending: "amber", Rejected: "red" };
export const COUNT_TONE: Record<string, Tone> = { Approved: "green", Draft: "amber", Cancelled: "slate" };
export const APPOINTMENT_TONE: Record<string, Tone> = { Booked: "blue", "Checked in": "green", Cancelled: "slate", "No-show": "amber" };
export const VISIT_TONE: Record<string, Tone> = { Waiting: "amber", "In consultation": "blue", Completed: "green", Cancelled: "slate" };
export const PERIOD_TONE: Record<string, Tone> = { Current: "green", Upcoming: "amber", Ended: "slate", Inactive: "slate" };
export const STOCK_IN_STATUS: Record<string, { label: string; tone: Tone }> = {
  DRAFT: { label: "Draft", tone: "amber" }, FINAL: { label: "Finalized", tone: "green" }, REVERSED: { label: "Reversed", tone: "red" },
};

// ---- patient dropdowns (GENDERS and TITLES: backend GENDERS, PATIENT_TITLES)
export const TITLES = ["Mr.", "Mrs.", "Ms.", "Master", "Baby"];
export const GENDERS = ["Male", "Female", "Transgender"];
export const MARITAL = ["Single", "Married", "Widowed", "Divorced", "Separated"];
export const BLOOD = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-", "Unknown"];
export const ID_TYPES = ["Aadhaar", "Voter ID", "PAN", "Passport", "Driving Licence", "Other"];
export const RELATIONS = ["Father", "Mother", "Spouse", "Son", "Daughter", "Brother", "Sister", "Friend", "Other"];
export const SMOKE = ["Never", "Former", "Current"];
export const COUNTRIES = ["India", "Nepal", "Bangladesh", "Bhutan", "Other"];
export const STATES = ["West Bengal", "Andaman and Nicobar Islands", "Andhra Pradesh", "Arunachal Pradesh", "Assam", "Bihar", "Chandigarh", "Chhattisgarh", "Delhi", "Goa", "Gujarat", "Haryana", "Himachal Pradesh", "Jammu and Kashmir", "Jharkhand", "Karnataka", "Kerala", "Ladakh", "Madhya Pradesh", "Maharashtra", "Manipur", "Meghalaya", "Mizoram", "Nagaland", "Odisha", "Puducherry", "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu", "Telangana", "Tripura", "Uttar Pradesh", "Uttarakhand"];
// Districts are offered for West Bengal; other states use free text.
export const DISTRICTS: Record<string, string[]> = {
  "West Bengal": ["Alipurduar", "Bankura", "Birbhum", "Cooch Behar", "Dakshin Dinajpur", "Darjeeling", "Hooghly", "Howrah", "Jalpaiguri", "Jhargram", "Kalimpong", "Kolkata", "Malda", "Murshidabad", "Nadia", "North 24 Parganas", "Paschim Bardhaman", "Paschim Medinipur", "Purba Bardhaman", "Purba Medinipur", "Purulia", "South 24 Parganas", "Uttar Dinajpur"],
};

// ---- OPD
export const WEEKDAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]; // 1 to 7 in the API
export const SLOT_MINUTES = { default: 15, min: 5, max: 120 }; // backend: SLOT_MINUTES_MIN, SLOT_MINUTES_MAX

/** The seven vitals in the order they are taken. Limits only stop typing errors. backend: VITAL_LIMITS */
export const VITALS = [
  { key: "pulse", label: "Pulse", unit: "per min", min: 0, max: 350 },
  { key: "bp_systolic", label: "BP upper", unit: "mmHg", min: 0, max: 350 },
  { key: "bp_diastolic", label: "BP lower", unit: "mmHg", min: 0, max: 250 },
  { key: "temperature_f", label: "Temperature", unit: "°F", min: 70, max: 115, decimal: true },
  { key: "respiration", label: "Respiration", unit: "per min", min: 0, max: 120 },
  { key: "spo2", label: "SpO2", unit: "%", min: 0, max: 100 },
  { key: "pain_score", label: "Pain score", unit: "0 to 10", min: 0, max: 10 },
  { key: "blood_sugar", label: "Blood sugar", unit: "mg/dL", min: 0, max: 1500 },
] as const;
export type VitalKey = (typeof VITALS)[number]["key"];

export const TEST_TYPES = ["Laboratory", "Radiology"] as const; // backend: TEST_TYPES
export const TEST_ORDER_TONE: Record<string, Tone> = { Ordered: "blue", Cancelled: "slate" };
export const PRESCRIPTION_ROUTES = ["Oral", "IV", "IM", "SC", "Topical", "Inhalation", "Eye drops", "Ear drops", "Nasal", "Rectal", "Sublingual"] as const; // backend: PRESCRIPTION_ROUTES
export const FREQUENCIES = ["Once a day", "Twice a day", "Three times a day", "Four times a day", "At bedtime", "When needed", "Single dose now"] as const;
export const DURATION_DAYS_MAX = 730; // backend: DURATION_DAYS_MAX
export const CONSULTATION_TEXT_MAX = 4000; // backend: CONSULTATION_TEXT_MAX
export const DIAGNOSIS_MAX = 1000; // backend: DIAGNOSIS_MAX

// ---- OPD menu rights (backend: OPD_SCREENS)
export type OpdScreen = "DOCTOR_SCHEDULE" | "APPOINTMENTS_DESK" | "VITALS" | "CONSULTATION" | "PRESCRIPTION" | "TEST_ORDERS" | "OPD_ISSUE" | "TEST_LIST";
export type OpdRights = Partial<Record<OpdScreen, { view: boolean; add: boolean; edit: boolean }>>;
/** Screen width below which the sidebar is a drawer. Same as Tailwind's `lg`. */
export const NARROW_SCREEN = "(max-width: 1023px)";
