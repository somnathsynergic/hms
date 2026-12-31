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
