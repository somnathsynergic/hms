"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { api, ApiError } from "@/lib/api";
import * as O from "@/config/constants";
import { repeated } from "@/lib/repeated";
import { CalendarClock, FileText, HeartPulse, IdCard, MapPin, Pencil, Phone, Plus, Share2, ShieldPlus, Trash2, User } from "lucide-react";
import { Alert, Button, Field, FileInput, Input, PageHeader, Select, Tabs, Textarea } from "@/components/ui";
import { useToast } from "@/components/Toast";
import AllergyBanner from "@/components/AllergyBanner";

const TABS = [
  { key: "0", label: "Identification", icon: IdCard }, { key: "1", label: "Personal", icon: User }, { key: "2", label: "Contact & Address", icon: MapPin },
  { key: "3", label: "Identity Document", icon: FileText }, { key: "4", label: "Emergency Contacts", icon: Phone }, { key: "5", label: "Insurance / Scheme", icon: ShieldPlus },
  { key: "6", label: "Medical Background", icon: HeartPulse }, { key: "7", label: "Referral", icon: Share2 }, { key: "8", label: "Audit", icon: CalendarClock },
];
const today = () => new Date().toISOString().slice(0, 10);
/** Where to go with the patient: back to the OPD screen that asked for the registration, else the patient's page. */
const after = (patientId: number) => {
  const back = new URLSearchParams(window.location.search).get("back");
  return back?.startsWith("/opd/") ? `${back}${back.includes("?") ? "&" : "?"}patient=${patientId}` : `/patients/${patientId}`;
};
const blank = () => ({
  hospital_uhid: "", registration_date: today(), abha_no: "", title: "Mr.", first_name: "", middle_name: "", last_name: "", gender: "Male",
  date_of_birth: "", age_years: "", age_months: "", age_days: "", marital_status: "", guardian_name: "", blood_group: "", occupation: "", photo: "",
  mobile: "", alt_mobile: "", email: "", address_line1: "", address_line2: "", city: "", district: "", state: "West Bengal", pin_code: "", country: "India",
  id_type: "", id_number: "", id_upload: "",
  emergency_contacts: [{ name: "", relationship: "", mobile: "", address: "", is_primary: true }] as any[],
  insurances: [] as any[], known_allergies: "No", allergy_details: [] as any[], medical_history: [] as any[],
  current_medications: "", smoking_alcohol: "", referred_by_doctor: "", referring_hospital: "",
});

const L = ({ t, req, children }: { t: string; req?: boolean; children: React.ReactNode }) => <Field label={t} req={req}>{children}</Field>;

export default function PatientForm({ id }: { id?: number }) {
  const router = useRouter();
  const toast = useToast();
  const [f, setF] = useState<any>(blank());
  const [tab, setTab] = useState(0);
  const [err, setErr] = useState("");
  const [dups, setDups] = useState<any[] | null>(null);
  const [audit, setAudit] = useState<any[]>([]);
  const [meta, setMeta] = useState<any>(null);
  const [edit, setEdit] = useState(!id);
  const [busy, setBusy] = useState(false);
  const [cats, setCats] = useState<any[]>([]);
  const [schemes, setSchemes] = useState<any[]>([]);

  useEffect(() => {
    Promise.all([api("/payment-categories"), api("/schemes")]).then(([c, sc]) => { setCats(c); setSchemes(sc); }).catch((e) => setErr(e.message));
  }, []);
  useEffect(() => {
    if (!id) return;
    api(`/patients/${id}`).then((p) => {
      setMeta(p);
      const n = blank();
      for (const k of Object.keys(n)) if (p[k] != null) (n as any)[k] = p[k];
      n.age_years = n.age_months = n.age_days = "" as any;
      // a quick registration has no title or emergency contact yet
      if (!p.title) n.title = p.gender === "Female" ? "Ms." : "Mr.";
      if (!p.emergency_contacts.length) n.emergency_contacts = blank().emergency_contacts;
      if (p.age_estimated) { n.date_of_birth = ""; n.age_years = String(parseInt(p.age) || 0) as any; }
      setF(n);
    }).catch((e) => setErr(e.message));
    api(`/patients/${id}/audit`).then(setAudit).catch(() => {});
  }, [id]);

  const s = (k: string, v: any) => setF((p: any) => ({ ...p, [k]: v }));
  const upd = (key: string, i: number, k: string, v: any) => setF((p: any) => ({ ...p, [key]: p[key].map((r: any, j: number) => (j === i ? { ...r, [k]: v } : r)) }));
  const add = (key: string, row: any) => setF((p: any) => ({ ...p, [key]: [...p[key], row] }));
  const del = (key: string, i: number) => setF((p: any) => ({ ...p, [key]: p[key].filter((_: any, j: number) => j !== i) }));
  const ro = !edit;
  const num = (v: any) => (v === "" || v == null ? null : Number(v));
  const nul = (v: any) => (v === "" ? null : v);

  const payload = () => ({
    ...f, abha_no: nul(f.abha_no), date_of_birth: nul(f.date_of_birth),
    age_years: f.date_of_birth ? null : num(f.age_years), age_months: f.date_of_birth ? null : num(f.age_months), age_days: f.date_of_birth ? null : num(f.age_days),
    middle_name: nul(f.middle_name), last_name: nul(f.last_name), marital_status: nul(f.marital_status), guardian_name: nul(f.guardian_name),
    blood_group: nul(f.blood_group), occupation: nul(f.occupation), photo: nul(f.photo), alt_mobile: nul(f.alt_mobile), email: nul(f.email),
    address_line2: nul(f.address_line2), id_type: nul(f.id_type), id_number: nul(f.id_number), id_upload: nul(f.id_upload),
    current_medications: nul(f.current_medications), smoking_alcohol: nul(f.smoking_alcohol),
    referred_by_doctor: nul(f.referred_by_doctor), referring_hospital: nul(f.referring_hospital),
    insurances: f.insurances.map(({ scheme_name: _sn, status: _st, ...i }: any) => ({ ...i, scheme_id: Number(i.scheme_id), tpa: nul(i.tpa), member_id: nul(i.member_id), policy_holder: nul(i.policy_holder),
      holder_relationship: nul(i.holder_relationship), sum_insured: num(i.sum_insured), valid_from: nul(i.valid_from), valid_till: nul(i.valid_till), card_upload: nul(i.card_upload) })),
    medical_history: f.medical_history.map((h: any) => ({ ...h, since_year: num(h.since_year), remarks: nul(h.remarks) })),
    emergency_contacts: f.emergency_contacts.map((c: any) => ({ ...c, address: nul(c.address) })),
  });

  const save = async (force = false) => {
    const twice = repeated(f.emergency_contacts.map((c: any) => c.mobile)) ? "Two emergency contacts have the same mobile number"
      : f.known_allergies === "Yes" && repeated(f.allergy_details.map((a: any) => a.allergen)) ? "The same allergen is entered twice"
      : repeated(f.medical_history.map((h: any) => h.condition)) ? "The same condition is entered twice in the medical history"
      : repeated(f.insurances.map((i: any) => i.scheme_id)) ? "The same scheme is added twice" : "";
    if (twice) return setErr(twice);
    setErr(""); setBusy(true);
    try {
      const p = id ? await api(`/patients/${id}`, { method: "PUT", body: payload() })
        : await api(`/patients${force ? "?force=true" : ""}`, { method: "POST", body: payload() });
      toast(id ? "Patient updated successfully" : `Patient registered: ${p.lsm_patient_id}`);
      router.push(id ? `/patients/${p.id}` : after(p.id));
      if (id) { setMeta(p); setEdit(false); setDups(null); }
    } catch (x) {
      const e = x as ApiError;
      if (e.status === 409 && (e.detail as any)?.code === "DUPLICATE_WARNING") setDups((e.detail as any).candidates);
      else setErr(e.message);
    } finally { setBusy(false); }
  };

  const districts = O.DISTRICTS[f.state];
  return (
    <div>
      <PageHeader title={id ? `${meta?.title ?? ""} ${meta?.first_name ?? "Patient"} ${meta?.last_name ?? ""}` : "Register patient"}
        eyebrow="Clinical" crumb={id ? meta?.lsm_patient_id : "Register"} subtitle={id ? `${meta?.lsm_patient_id ?? ""} · UHID ${meta?.hospital_uhid ?? "—"}` : "Complete each tab, then register"}>
        {meta?.incomplete_registration && <span className="badge-amber">Incomplete registration</span>}
        {id && !edit && <Button icon={Pencil} onClick={() => setEdit(true)}>Edit</Button>}
      </PageHeader>
      {f.known_allergies === "Yes" && <AllergyBanner allergies={f.allergy_details} className="mb-4" />}
      <Tabs className="mb-5" tabs={id ? TABS : TABS.slice(0, 8)} value={String(tab)} onChange={(k) => setTab(Number(k))} />
      <form onSubmit={(e) => { e.preventDefault(); save(); }} className="rounded-2xl p-6 ring-1 ring-brand-100">
        <fieldset key={tab} disabled={ro} className="animate-fade-in grid gap-5 md:grid-cols-3 [&>*]:min-w-0">
          {tab === 0 && <>
            <L t="LSM Patient ID"><Input disabled value={meta?.lsm_patient_id ?? "Auto-generated (e.g. LSP-000123)"} /></L>
            <L t="Hospital UHID" req><Input required value={f.hospital_uhid} onChange={(e) => s("hospital_uhid", e.target.value)} /></L>
            <L t="Registration Date" req><Input type="date" required value={f.registration_date} onChange={(e) => s("registration_date", e.target.value)} /></L>
            <L t="Entered On"><Input disabled value={meta?.created_at ? new Date(meta.created_at).toLocaleString() : "System timestamp"} /></L>
            <L t="ABHA No. (14 digits)">
              {/* no maxLength: it would cut a pasted 12-3456-7890-1234 before the separators are removed */}
              <Input inputMode="numeric" pattern="[0-9]{14}" title="Enter all 14 digits" value={f.abha_no} onChange={(e) => s("abha_no", e.target.value.replace(/\D/g, "").slice(0, 14))} />
              <span className={`block text-right text-xs ${f.abha_no && f.abha_no.length < 14 ? "text-amber-700" : "text-slate-500"}`}>{(f.abha_no ?? "").length}/14 digits</span>
            </L>
          </>}
          {tab === 1 && <>
            <L t="Title" req><Select value={f.title} onChange={(e) => s("title", e.target.value)}>{O.TITLES.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="First Name" req><Input required value={f.first_name} onChange={(e) => s("first_name", e.target.value)} /></L>
            <L t="Middle Name"><Input value={f.middle_name} onChange={(e) => s("middle_name", e.target.value)} /></L>
            <L t="Last Name"><Input value={f.last_name} onChange={(e) => s("last_name", e.target.value)} /></L>
            <L t="Gender" req><Select value={f.gender} onChange={(e) => s("gender", e.target.value)}>{O.GENDERS.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="Date of Birth (or Age)" req={!f.age_years && !f.age_months && !f.age_days}><Input type="date" max={today()} value={f.date_of_birth} onChange={(e) => s("date_of_birth", e.target.value)} /></L>
            <L t="Age — Years / Months / Days (if DOB unknown)">
              <div className="flex gap-2">{(["age_years", "age_months", "age_days"] as const).map((k, i) =>
                <Input key={k} type="number" min={0} placeholder={["Y", "M", "D"][i]} disabled={ro || !!f.date_of_birth} value={f[k]} onChange={(e) => s(k, e.target.value)} />)}</div>
              {meta?.age_estimated && <span className="text-xs text-amber-700">Age estimated (current: {meta.age})</span>}
            </L>
            <L t="Marital Status"><Select value={f.marital_status} onChange={(e) => s("marital_status", e.target.value)}><option value="">—</option>{O.MARITAL.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="Father's / Spouse's Name"><Input value={f.guardian_name} onChange={(e) => s("guardian_name", e.target.value)} /></L>
            <L t="Blood Group"><Select value={f.blood_group} onChange={(e) => s("blood_group", e.target.value)}><option value="">—</option>{O.BLOOD.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="Occupation"><Input value={f.occupation} onChange={(e) => s("occupation", e.target.value)} /></L>
            <L t="Photo"><FileInput accept="image/*" value={f.photo} disabled={ro} onChange={(d) => s("photo", d)} /></L>
          </>}
          {tab === 2 && <>
            <L t="Mobile" req><Input required inputMode="numeric" maxLength={10} pattern="\d{10}" title="10 digits" value={f.mobile} onChange={(e) => s("mobile", e.target.value)} /></L>
            <L t="Alternate Mobile"><Input inputMode="numeric" maxLength={10} pattern="\d{10}" title="10 digits" value={f.alt_mobile} onChange={(e) => s("alt_mobile", e.target.value)} /></L>
            <L t="Email"><Input type="email" value={f.email} onChange={(e) => s("email", e.target.value)} /></L>
            <L t="Address Line 1" req><Input required value={f.address_line1} onChange={(e) => s("address_line1", e.target.value)} /></L>
            <L t="Address Line 2"><Input value={f.address_line2} onChange={(e) => s("address_line2", e.target.value)} /></L>
            <L t="City / Village" req><Input required value={f.city} onChange={(e) => s("city", e.target.value)} /></L>
            <L t="State" req><Select value={f.state} onChange={(e) => setF((p: any) => ({ ...p, state: e.target.value, district: "" }))}>{O.STATES.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="District" req>{districts
              ? <Select required value={f.district} onChange={(e) => s("district", e.target.value)}><option value="">—</option>{districts.map((x) => <option key={x}>{x}</option>)}</Select>
              : <Input required value={f.district} onChange={(e) => s("district", e.target.value)} />}</L>
            <L t="PIN Code" req><Input required inputMode="numeric" maxLength={6} pattern="\d{6}" title="6 digits" value={f.pin_code} onChange={(e) => s("pin_code", e.target.value)} /></L>
            <L t="Country" req><Select value={f.country} onChange={(e) => s("country", e.target.value)}>{O.COUNTRIES.map((x) => <option key={x}>{x}</option>)}</Select></L>
          </>}
          {tab === 3 && <>
            <L t="ID Type"><Select value={f.id_type} onChange={(e) => s("id_type", e.target.value)}><option value="">—</option>{O.ID_TYPES.map((x) => <option key={x}>{x}</option>)}</Select></L>
            <L t="ID Number" req={!!f.id_type}><Input required={!!f.id_type} value={f.id_number} onChange={(e) => s("id_number", e.target.value)} />
              {f.id_type === "Aadhaar" && <span className="text-xs text-slate-500">Only the last 4 digits are stored and shown.</span>}</L>
            <L t="ID Upload"><FileInput accept="image/*,application/pdf" value={f.id_upload} disabled={ro} onChange={(d) => s("id_upload", d)} /></L>
          </>}
          {tab === 4 && <div className="md:col-span-3 space-y-3">
            {f.emergency_contacts.map((c: any, i: number) => (
              <div key={i} className="grid md:grid-cols-5 gap-2 items-end rounded-lg bg-slate-50 p-4 ring-1 ring-slate-200">
                <L t="Name" req><Input required value={c.name} onChange={(e) => upd("emergency_contacts", i, "name", e.target.value)} /></L>
                <L t="Relationship" req><Select required value={c.relationship} onChange={(e) => upd("emergency_contacts", i, "relationship", e.target.value)}><option value="">—</option>{O.RELATIONS.map((x) => <option key={x}>{x}</option>)}</Select></L>
                <L t="Mobile" req><Input required maxLength={10} pattern="\d{10}" value={c.mobile} onChange={(e) => upd("emergency_contacts", i, "mobile", e.target.value)} /></L>
                <L t="Address"><Input value={c.address ?? ""} onChange={(e) => upd("emergency_contacts", i, "address", e.target.value)} /></L>
                <div className="text-sm flex items-center gap-3">{i === 0 ? <span className="text-green-700">Primary</span> : <Button variant="danger" size="sm" onClick={() => del("emergency_contacts", i)}><Trash2 className="size-3.5" />Remove</Button>}</div>
              </div>))}
            <Button variant="secondary" size="sm" onClick={() => add("emergency_contacts", { name: "", relationship: "", mobile: "", address: "", is_primary: false })}><Plus className="size-3.5" />Add contact</Button>
          </div>}
          {tab === 5 && <div className="md:col-span-3 space-y-3">
            {f.insurances.map((c: any, i: number) => (
              <div key={i} className="grid md:grid-cols-4 gap-2 rounded-lg bg-slate-50 p-4 ring-1 ring-slate-200">
                <L t="Coverage Type" req><Select required value={c.coverage_type} onChange={(e) => setF((p: any) => ({ ...p, insurances: p.insurances.map((r: any, j: number) => (j === i ? { ...r, coverage_type: e.target.value, scheme_id: "" } : r)) }))}>
                  <option value="">Select…</option>{cats.filter((x) => x.is_active || x.name === c.coverage_type).map((x) => <option key={x.id}>{x.name}</option>)}</Select></L>
                <L t="Scheme / Insurer Name" req><Select required disabled={ro || !c.coverage_type} value={c.scheme_id ?? ""} onChange={(e) => upd("insurances", i, "scheme_id", e.target.value)}>
                  <option value="">{c.coverage_type ? "Select scheme…" : "Choose coverage type first"}</option>
                  {schemes.filter((x) => x.payment_category_name === c.coverage_type && (x.is_active || x.id === c.scheme_id) && !f.insurances.some((o: any, j: number) => j !== i && Number(o.scheme_id) === x.id)).map((x) => <option key={x.id} value={x.id}>{x.name}</option>)}</Select>
                  {c.coverage_type && !schemes.some((x) => x.payment_category_name === c.coverage_type && x.is_active) && <span className="hint">No schemes defined for this category — add them in Scheme master.</span>}</L>
                <L t="TPA"><Input value={c.tpa ?? ""} onChange={(e) => upd("insurances", i, "tpa", e.target.value)} /></L>
                <L t="Card / Policy No." req><Input required value={c.card_no} onChange={(e) => upd("insurances", i, "card_no", e.target.value)} /></L>
                <L t="Member ID"><Input value={c.member_id ?? ""} onChange={(e) => upd("insurances", i, "member_id", e.target.value)} /></L>
                <L t="Policy Holder"><Input value={c.policy_holder ?? ""} onChange={(e) => upd("insurances", i, "policy_holder", e.target.value)} /></L>
                <L t="Holder Relationship"><Select value={c.holder_relationship ?? ""} onChange={(e) => upd("insurances", i, "holder_relationship", e.target.value)}><option value="">—</option><option>Self</option>{O.RELATIONS.map((x) => <option key={x}>{x}</option>)}</Select></L>
                <L t="Sum Insured (₹)"><Input type="number" min={0} value={c.sum_insured ?? ""} onChange={(e) => upd("insurances", i, "sum_insured", e.target.value)} /></L>
                <L t="Valid From"><Input type="date" value={c.valid_from ?? ""} onChange={(e) => upd("insurances", i, "valid_from", e.target.value)} /></L>
                <L t="Valid Till"><Input type="date" value={c.valid_till ?? ""} onChange={(e) => upd("insurances", i, "valid_till", e.target.value)} /></L>
                <L t="Card Upload"><FileInput accept="image/*,application/pdf" value={c.card_upload} disabled={ro} onChange={(d) => upd("insurances", i, "card_upload", d)} /></L>
                <div className="flex items-end justify-between text-sm">
                  <span className={c.valid_till && c.valid_till < today() ? "text-red-600" : "text-green-700"}>{c.valid_till && c.valid_till < today() ? "Expired" : "Active"}</span>
                  <Button variant="danger" size="sm" onClick={() => del("insurances", i)}><Trash2 className="size-3.5" />Remove</Button></div>
              </div>))}
            <Button variant="secondary" size="sm" onClick={() => add("insurances", { coverage_type: cats.find((x) => x.is_active)?.name ?? "", scheme_id: "", card_no: "" })}><Plus className="size-3.5" />Add scheme / policy</Button>
          </div>}
          {tab === 6 && <>
            <L t="Known Allergies" req><Select value={f.known_allergies} onChange={(e) => s("known_allergies", e.target.value)}><option>Yes</option><option>No</option><option>Unknown</option></Select></L>
            {f.known_allergies === "Yes" && <div className="md:col-span-3 space-y-2">
              <div className="text-sm font-medium">Allergy details <span className="btn-danger btn-sm">*</span></div>
              {f.allergy_details.map((a: any, i: number) => (<div key={i} className="flex gap-2">
                <Input required placeholder="Allergen" value={a.allergen} onChange={(e) => upd("allergy_details", i, "allergen", e.target.value)} />
                <Input placeholder="Reaction" value={a.reaction ?? ""} onChange={(e) => upd("allergy_details", i, "reaction", e.target.value)} />
                <Button variant="danger" size="sm" onClick={() => del("allergy_details", i)}><Trash2 className="size-3.5" />Remove</Button></div>))}
              <Button variant="secondary" size="sm" onClick={() => add("allergy_details", { allergen: "", reaction: "" })}><Plus className="size-3.5" />Add allergen</Button></div>}
            <div className="md:col-span-3 space-y-2">
              <div className="text-sm font-medium">Medical history</div>
              {f.medical_history.map((h: any, i: number) => (<div key={i} className="flex gap-2">
                <Input required placeholder="Condition (e.g. DM, HTN, CKD)" value={h.condition} onChange={(e) => upd("medical_history", i, "condition", e.target.value)} />
                <Input className="max-w-28" type="number" placeholder="Since (year)" value={h.since_year ?? ""} onChange={(e) => upd("medical_history", i, "since_year", e.target.value)} />
                <Input placeholder="Remarks" value={h.remarks ?? ""} onChange={(e) => upd("medical_history", i, "remarks", e.target.value)} />
                <Button variant="danger" size="sm" onClick={() => del("medical_history", i)}><Trash2 className="size-3.5" />Remove</Button></div>))}
              <Button variant="secondary" size="sm" onClick={() => add("medical_history", { condition: "", since_year: "", remarks: "" })}><Plus className="size-3.5" />Add condition</Button></div>
            <div className="md:col-span-2"><L t="Current Medications"><Textarea value={f.current_medications} onChange={(e) => s("current_medications", e.target.value)} /></L></div>
            <L t="Smoking / Alcohol"><Select value={f.smoking_alcohol} onChange={(e) => s("smoking_alcohol", e.target.value)}><option value="">—</option>{O.SMOKE.map((x) => <option key={x}>{x}</option>)}</Select></L>
          </>}
          {tab === 7 && <>
            <L t="Referred By (Doctor)"><Input value={f.referred_by_doctor} onChange={(e) => s("referred_by_doctor", e.target.value)} /></L>
            <L t="Referring Hospital / Clinic"><Input value={f.referring_hospital} onChange={(e) => s("referring_hospital", e.target.value)} /></L>
          </>}
        </fieldset>
        {tab === 8 && <div className="text-sm space-y-3">
          <div>Status: <b>{meta?.patient_status}</b> · Created {meta?.created_by} {meta?.created_at && new Date(meta.created_at).toLocaleString()} · Modified {meta?.modified_by} {meta?.modified_at && new Date(meta.modified_at).toLocaleString()}</div>
          <table className="tbl"><thead><tr><th>When</th><th>Field</th><th>Old</th><th>New</th><th>By</th></tr></thead>
            <tbody>{audit.map((a) => <tr key={a.id}><td>{new Date(a.changed_at).toLocaleString()}</td><td>{a.field}</td><td>{a.old_value}</td><td>{a.new_value}</td><td>{a.changed_by}</td></tr>)}
              {!audit.length && <tr><td className="text-slate-500" colSpan={5}>No changes recorded</td></tr>}</tbody></table></div>}

        {dups && <div className="mt-6"><Alert kind="warn"><p className="mb-2 font-semibold">A patient with the same mobile, name and date of birth already exists:</p>
          <ul className="mb-3 list-disc pl-5">{dups.map((d) => <li key={d.id}>{d.lsm_patient_id} · UHID {d.hospital_uhid} · {d.first_name} {d.last_name ?? ""} · {d.mobile}</li>)}</ul>
          <div className="flex gap-2"><Button variant="secondary" onClick={() => router.push(id ? `/patients/${dups[0].id}` : after(dups[0].id))}>Use existing</Button>
            <Button onClick={() => save(true)}>Create anyway</Button></div></Alert></div>}
        {err && <div className="mt-6"><Alert>{err}</Alert></div>}
        {edit && tab !== 8 && <div className="mt-8 flex items-center justify-between border-t border-slate-100 pt-5">
          <div className="flex gap-2"><Button variant="secondary" disabled={tab === 0}  onClick={() => setTab(tab - 1)}>Back</Button>
            <Button variant="secondary" disabled={tab >= 7} onClick={() => setTab(tab + 1)}>Next</Button></div>
          <div className="flex gap-2">{id && <Button variant="ghost" onClick={() => location.reload()}>Cancel</Button>}
            <Button type="submit" loading={busy}>{busy ? "Saving…" : id ? "Save changes" : "Register patient"}</Button></div></div>}
      </form>
    </div>
  );
}
