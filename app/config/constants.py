"""Fixed values used in the code. Use them as constants.NAME.

"schema.sql too" marks a value the database also checks (CHECK) or seeds: change both together.
Statuses written inside SQL text stay in that SQL.
"frontend too" marks a value repeated in frontend/src/config/constants.ts.
"""

# ---- choices offered on screens and accepted by the API
PAYER_TYPES = ("Ayushman Bharat", "Medical insurance", "Direct cash")                    # schema.sql too, frontend too
WARD_TYPES = ("ITU", "General", "Executive")                                             # schema.sql too, frontend too
CHARGE_TYPES = ("Day rate", "Test", "Procedure", "Equipment")                            # schema.sql too
EQUIPMENT_RATE_UNITS = ("Per day", "Per hour")                                           # schema.sql too
RATE_UNITS = (*EQUIPMENT_RATE_UNITS, "Per test", "Per procedure")                        # schema.sql too
CHARGE_BASES = ("Day rate", "Per item", "Fixed amount")                                  # schema.sql too
ADMISSION_TYPES = ("Emergency", "Planned", "Transfer")                                   # schema.sql too
ADMISSION_SOURCES = ("OPD", "Emergency", "Ward transfer", "Referral", "Direct")          # schema.sql too
DISCHARGE_TYPES = ("Normal", "Against advice", "Referred", "Transferred to another department", "Death")  # schema.sql too
STORE_TYPES = ("Main store", "Pharmacy", "OT", "Ward")                                   # schema.sql too
COUNT_TYPES = ("Opening stock", "Physical count", "Adjustment")                          # schema.sql too
EQUIPMENT_STATUSES = ("Available", "In use", "Under repair")                             # schema.sql too
RETURN_CONDITIONS = ("Resaleable", "Damaged", "Opened or unsealed")                      # schema.sql too
DAMAGE_REASONS = ("Expired", "Broken or physically damaged", "Leakage or spillage", "Contaminated or sterility lost",
                  "Storage or cold-chain failure", "Recalled by manufacturer", "Lost or missing", "Others")
ACTIVE_STATUSES = ("Active", "Inactive")                                                 # schema.sql too, frontend too
BED_COLOURS = ("green", "red", "amber", "blue", "slate")
PAYMENT_MODES = ("NEFT", "RTGS", "IMPS", "UPI", "Cheque")
TENANT_TYPES = ("HOSPITAL", "OPERATOR")
GENDERS = ("Male", "Female", "Transgender")   # frontend too
PATIENT_TITLES = ("Mr.", "Mrs.", "Ms.", "Master", "Baby")   # frontend too
STAFF_TITLES = ("Dr.", "Mr.", "Ms.", "Mrs.", "Sr.")
YES_NO_UNKNOWN = ("Yes", "No", "Unknown")

# ---- names of master records that the code looks for (schema.sql too)
DOCTOR = "Doctor"
NURSE = "Nurse"
BED_VACANT = "Vacant"
BED_OCCUPIED = "Occupied"
BED_CLEANING = "Cleaning"
BED_BLOCKED = "Blocked"

CONTROLLED_SCHEDULES = ("H1", "X", "Narcotic")   # medicines that need a prescriber, frontend too

# ---- limits
MAX_DATA_URL_CHARS = 3_000_000      # an attached photo or document, as a base64 data URL
MAX_UPLOAD_BYTES = 5_000_000        # bulk upload file
MAX_UPLOAD_ROWS = 2000
MAX_UPLOAD_ERRORS = 100             # row errors returned
MAX_STOCK_IN_ITEMS = 500
MAX_DOCUMENT_NO_LENGTH = 16         # GST limit for invoice numbers; used for every document
PATIENT_SEARCH_WORDS = 6
PATIENT_SEARCH_LIMIT = 200
EXPIRY_ALERT_DAYS = 90
REGISTER_DAYS = 30                  # period a register shows when no dates are given
FUTURE_TIME_MINUTES = 5             # how far ahead a recorded time may be (clock differences)

# ---- defaults
DEFAULT_COUNTRY = "India"
DEFAULT_STATE = "West Bengal"
SESSION_COOKIE = "hms_session"

# ---- document type: (name on screen, start of the default prefix)
DOC_TYPES = {
    "STOCK_IN": ("Stock in", "SIN"), "ISSUE": ("Issue", "ISS"), "DAMAGE": ("Damage", "DMG"), "RETURN": ("Return", "RET"),
    "INVOICE": ("Invoice", "INV"), "CREDIT_NOTE": ("Credit note", "CRN"), "DEBIT_NOTE": ("Debit note", "DBN"),
    "IP_ADMISSION": ("IP number", "IP"), "REQUISITION": ("Requisition", "REQ"), "COUNT": ("Stock count", "CNT"),
    "OPD_VISIT": ("OPD visit", "OPD"),
}

# ---- OPD menu rights: the submenu names under menu "OPD" in usr.md_menus (frontend too)
TIMEZONE = "Asia/Kolkata"           # "today" and slot times in OPD
SLOT_MINUTES_MIN, SLOT_MINUTES_MAX = 5, 120   # frontend and schema.sql too

APPOINTMENT_STATUSES = ("Booked", "Checked in", "Cancelled", "No-show")   # schema.sql and frontend too

# lowest and highest accepted reading. They only stop typing errors. schema.sql and frontend too
VITAL_LIMITS = {"pulse": (0, 350), "bp_systolic": (0, 350), "bp_diastolic": (0, 250), "temperature_f": (70, 115),
                "respiration": (0, 120), "spo2": (0, 100), "pain_score": (0, 10), "blood_sugar": (0, 1500)}

TEST_TYPES = ("Laboratory", "Radiology")   # schema.sql and frontend too

PRESCRIPTION_ROUTES = ("Oral", "IV", "IM", "SC", "Topical", "Inhalation", "Eye drops", "Ear drops", "Nasal", "Rectal",
                       "Sublingual")   # frontend too
DURATION_DAYS_MAX = 730             # frontend too

CONSULTATION_TEXT_MAX = 4000        # complaint, advice, added note. frontend too
DIAGNOSIS_MAX = 1000                # the limit of the admission form, which takes the diagnosis over. frontend too

OPD_MENU = "OPD"
OPD_SCREENS = ("DOCTOR_SCHEDULE", "APPOINTMENTS_DESK", "VITALS", "CONSULTATION", "PRESCRIPTION", "TEST_ORDERS",
               "OPD_ISSUE", "TEST_LIST")
