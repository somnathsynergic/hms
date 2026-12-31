"""SQL shared by the pharmacy controllers."""
PATIENT = "concat_ws(' ', pt.title, pt.first_name, pt.middle_name, pt.last_name) AS patient_name, pt.lsm_patient_id, pt.hospital_uhid, pt.mobile"
