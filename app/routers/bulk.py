"""Excel / CSV templates and bulk upload for every master.

Each row goes through the same create function (and rules) as the screen's Add form. An upload only
adds records, and is all-or-nothing: if any row fails, nothing is saved.
"""
import csv
import io
from dataclasses import dataclass, field
from datetime import date, datetime

from fastapi import APIRouter, Depends, File, HTTPException, Header, Response, UploadFile
from openpyxl import load_workbook, Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation
from pydantic import ValidationError
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from ..modules.hospital_setup import controller as hospital_setup, models as hospital_setup_models
from ..modules.staff import controller as staff, models as staff_models
from ..modules.tariff import controller as tariff, controller_rates as tariff_rates, models as tariff_models
from ..modules.vendor import controller as vendor, models as vendor_models
from ..modules.ward_bed import controller as ward_bed, models as ward_bed_models
from ..shared.database import get_hms, hms_engine
from ..shared.db_helpers import one, rows
from ..shared.security import CurrentUser, current_user
from . import products, stock


router = APIRouter(prefix="/bulk", tags=["bulk upload"])
MAX_BYTES, MAX_ROWS = 5_000_000, 2000


@dataclass
class Col:
    name: str                       # column header in the file
    note: str = ""
    req: bool = False
    kind: str = "text"              # text | int | number | bool | date
    key: str = ""                   # model field, when different from the header
    choices: tuple = ()
    ref: str = ""                   # master table to look the value up in (by name or code)
    scope: tuple = ()               # (column of the ref table, model field that holds the parent id)
    tenant: bool = False            # ref table is per tenant
    group: str = ""                 # nested object: attributes | contacts | banking

    @property
    def field(self):
        return self.key or self.name


@dataclass
class Master:
    title: str
    model: type
    create: callable                # (model, tenant_id, db, user)
    cols: list
    tenant: bool = False
    dup: str = ""                   # SQL finding an existing record, for masters the database would not stop
    fixed: dict = field(default_factory=dict)


def active(note="Yes if left empty"):
    return Col("is_active", note, kind="bool")


def plain(fn):
    return lambda b, t, db, u: fn(b, db, u)


def scoped(fn):
    return lambda b, t, db, u: fn(b, t, db, u)


def route(path):
    return next(r.endpoint for r in products.router.routes if r.path == path and "POST" in r.methods)


ORDER = Col("sort_order", "0 to 999", kind="int")
DESC = Col("description")
NAME = Col("name", req=True)


MASTERS = {
    "tenants": Master("Tenant", hospital_setup_models.TenantIn, plain(hospital_setup.add_tenant), [
        NAME, Col("tenant_type", choices=("HOSPITAL", "OPERATOR")), Col("address"), Col("phone"), Col("email"), active()],
        dup="SELECT 1 x FROM md_tenant WHERE lower(name)=lower(:name)"),
    "departments": Master("Department", hospital_setup_models.DeptIn, scoped(hospital_setup.add_dept), [NAME, DESC, active()], tenant=True,
                          dup="SELECT 1 x FROM md_department WHERE tenant_id=:t AND lower(name)=lower(:name)"),
    "wards": Master("Ward", ward_bed_models.WardIn, scoped(ward_bed.add_ward), [
        Col("department", "Department name or code", True, key="department_id", ref="md_department", tenant=True),
        NAME, Col("ward_type", req=True, choices=("ITU", "General", "Executive")), active()], tenant=True,
        dup="SELECT 1 x FROM md_ward WHERE tenant_id=:t AND lower(name)=lower(:name)"),
    "beds": Master("Bed", ward_bed_models.BedIn, scoped(ward_bed.add_bed), [
        Col("ward", "Ward name or code", True, key="ward_id", ref="md_ward", tenant=True),
        Col("bed_no", "Letters, numbers, - and /", True),
        Col("bed_category", "Bed category name or code", True, key="bed_category_id", ref="md_bed_category"),
        Col("bed_status", "Default status if left empty", key="bed_status_id", ref="md_bed_status"),
        Col("remarks"), active()], tenant=True),
    "packages": Master("Package", tariff_models.PackageIn, scoped(tariff_rates.add_package), [
        Col("payer_type", req=True, choices=("Ayushman Bharat", "Medical insurance", "Direct cash")), Col("code", req=True), NAME,
        Col("amount", req=True, kind="number"), Col("upper_limit", "Limit in rupees", True, kind="number"), Col("effective_from", "DD-MM-YYYY or YYYY-MM-DD", True, kind="date"),
        Col("effective_to", "Leave empty if it has no end date", kind="date"), active()], tenant=True),
    "rates": Master("Rate", tariff_models.RateIn, scoped(tariff_rates.add_rate), [
        Col("charge_type", req=True, choices=("Day rate", "Test", "Procedure", "Equipment")),
        Col("ward_type", "Day rate only", choices=("ITU", "General", "Executive")),
        Col("name", "Test, procedure or equipment. Leave empty for a day rate"),
        Col("unit", "Equipment only: per day or per hour", choices=("Per day", "Per hour")),
        Col("amount", req=True, kind="number"), Col("effective_from", "DD-MM-YYYY or YYYY-MM-DD", True, kind="date"),
        Col("effective_to", "Leave empty if it has no end date", kind="date"), active()], tenant=True),
    "payment-categories": Master("Payment Category", tariff_models.PaymentCategoryIn, plain(tariff.add_payment_category), [NAME, DESC, ORDER, active()]),
    "schemes": Master("Scheme", tariff_models.SchemeIn, plain(tariff.add_scheme), [
        Col("payment_category", "Payment category name or code", True, key="payment_category_id", ref="md_payment_category"),
        NAME, DESC, active()]),
    "bed-categories": Master("Bed Category", ward_bed_models.BedCategoryIn, plain(ward_bed.add_bed_category), [NAME, DESC, ORDER, active()]),
    "bed-statuses": Master("Bed Status", ward_bed_models.BedStatusIn, plain(ward_bed.add_bed_status), [
        NAME, DESC, Col("color", choices=("green", "red", "amber", "blue", "slate")), Col("is_default", "Only one status can be the default", kind="bool"), active()]),
    "staff-categories": Master("Staff Category", staff_models.StaffCategoryIn, plain(staff.add_staff_category), [
        NAME, Col("code_prefix", "2 to 4 letters, e.g. DR", True), DESC, ORDER, active()]),
    "designations": Master("Designation", staff_models.DesignationIn, plain(staff.add_designation), [
        Col("staff_category", "Staff category name or code", True, key="staff_category_id", ref="md_staff_category"), NAME, active()]),
    "employees": Master("Employee", staff_models.EmployeeIn, scoped(staff.add_employee), [
        Col("staff_category", "Staff category name or code", True, key="staff_category_id", ref="md_staff_category"),
        Col("title", req=True, choices=staff_models.TITLES), Col("full_name", req=True),
        Col("designation", "Designation name or code, within the staff category", True, key="designation_id", ref="md_designation", scope=("staff_category_id", "staff_category_id")),
        Col("mobile", "10 digits"), Col("registration_no"), Col("status", choices=("Active", "Inactive"))], tenant=True,
        dup="SELECT 1 x FROM md_employee WHERE tenant_id=:t AND lower(full_name)=lower(:full_name) AND designation_id=:designation_id"),
    "manufacturers": Master("Manufacturer", vendor_models.ManufacturerIn, plain(vendor.add_manufacturer), [NAME, active()]),
    "vendors": Master("Vendor", vendor_models.VendorIn, plain(vendor.add_vendor), [
        NAME, Col("vendor_type", "Vendor type name", True, key="vendor_type_id", ref="md_vendor_type"),
        Col("status", choices=("Active", "Inactive")), Col("onboarding_date", "YYYY-MM-DD; today if left empty", kind="date"),
        Col("reg_address_line1", req=True), Col("reg_address_line2"), Col("reg_city", req=True), Col("reg_state", req=True),
        Col("reg_pincode", req=True), Col("reg_country", "India if left empty"),
        *[Col(f"{p}_{f}") for p in ("billing", "shipping") for f in ("address_line1", "city", "state", "pincode")],
        Col("gstin"), Col("pan", req=True), Col("tan"),
        Col("contact_person", "Primary contact. Fill with phone_no and email", group="contacts"), Col("designation", group="contacts"),
        Col("phone_no", group="contacts"), Col("email", group="contacts"), Col("website", group="contacts"),
        Col("bank_name", "Primary bank account. Fill with account_no and ifsc_code", group="banking"), Col("account_no", group="banking"),
        Col("ifsc_code", group="banking"), Col("branch_name", group="banking"),
        Col("payment_mode_pref", choices=("NEFT", "RTGS", "IMPS", "UPI", "Cheque"), group="banking")]),
    "units": Master("Unit", products.NameIn, plain(route("/units")), [NAME, active()]),
    "categories": Master("Category", products.NameIn, plain(route("/categories")), [NAME, active()]),
    "subcategories": Master("Subcategory", products.SubcategoryIn, plain(route("/subcategories")), [
        Col("category", "Category name or code", True, key="category_id", ref="md_category"), NAME, active()]),
    "product-groups": Master("Group", products.GroupIn, plain(route("/product-groups")), [
        Col("category", "Category name or code", True, key="category_id", ref="md_category"),
        Col("subcategory", "Subcategory name or code, within the category", True, key="subcategory_id", ref="md_subcategory", scope=("category_id", "category_id")),
        NAME, active()]),
}


def _attr(name, note="", req=False, **kw):
    return Col(name, note, req, group="attributes", **kw)


def _choices(model, name):
    return tuple(x for x in model.model_fields[name].annotation.__args__ if x)


def _product(kind, title, attrs):
    # Code is generated; manufacturer, vendor, unit and classification are added by editing the saved product.
    return Master(title, products.ProductIn, plain(products.add_product), [
        Col("name", req=True), *[c for c in attrs if c.req], Col("pack_size", "e.g. 10 tablets per strip", True),
        Col("gst_rate", "Percent, 0 to 100", True, kind="number"), *[c for c in attrs if not c.req], Col("short_name"), Col("hsn_code"),
        Col("mrp", kind="number"), Col("reorder_level", kind="int"), Col("barcode"), DESC, active()],
        fixed={"product_type": kind},
        dup="SELECT 1 x FROM md_product WHERE product_type=:product_type AND lower(name)=lower(:name) AND lower(coalesce(pack_size,''))=lower(:pack_size) "
            "AND lower(coalesce(attributes->>'strength',''))=lower(:strength) AND lower(coalesce(attributes->>'size_spec',''))=lower(:size_spec)")


MASTERS["products-medicine"] = _product("medicine", "Medicine", [
    _attr("strength", "e.g. 500 mg", True), _attr("generic_name", "Generic name / composition"),
    _attr("dosage_form", choices=_choices(products.MedicineAttrs, "dosage_form")),
    _attr("route", choices=_choices(products.MedicineAttrs, "route")),
    _attr("drug_schedule", choices=_choices(products.MedicineAttrs, "drug_schedule")),
    _attr("storage", choices=_choices(products.MedicineAttrs, "storage")),
    _attr("prescription_required", kind="bool"), _attr("high_alert", kind="bool")])


MASTERS["products-instrument"] = _product("instrument", "Instrument", [
    _attr("model_number"), _attr("catalogue_number"), _attr("size_spec"), _attr("material"),
    _attr("usage", choices=_choices(products.InstrumentAttrs, "usage")),
    _attr("sterilisation", choices=_choices(products.InstrumentAttrs, "sterilisation")),
    _attr("risk_class", choices=_choices(products.InstrumentAttrs, "risk_class")),
    _attr("warranty_months", kind="int"), _attr("calibration_months", kind="int"), _attr("serial_tracked", kind="bool"), _attr("batch_tracked", kind="bool"), _attr("implant", kind="bool")])


def _master(key):
    if key not in MASTERS:
        raise HTTPException(404, "Unknown master")
    return MASTERS[key]


def _tenant(db, m, tenant):
    if not m.tenant:
        return None
    if tenant is None or not one(db, "SELECT 1 x FROM md_tenant WHERE id=:i AND is_active", i=tenant):
        raise HTTPException(400, "Select an active tenant first")
    return tenant


# ---------------- Shared file handling ----------------
def _download(wb, key):
    out = io.BytesIO()
    wb.save(out)
    return Response(out.getvalue(), media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                    headers={"Content-Disposition": f'attachment; filename="{key}-template.xlsx"'})


def _records(file: UploadFile, cols: list, max_rows: int):
    """Read an uploaded file into (row number, {column: text}) pairs, checking the header against the template."""
    content = file.file.read(MAX_BYTES + 1)
    if len(content) > MAX_BYTES:
        raise HTTPException(400, "The file must be under 5 MB")
    table = _read(file.filename or "", content)
    header = [_cell(h).rstrip("*").strip().lower() for h in (table[0] if table else [])]
    known = [c.name for c in cols]
    unknown = [h for h in header if h and h not in known]
    missing = [c.name for c in cols if c.req and c.name not in header]
    if unknown or missing or not any(header):
        raise HTTPException(400, "The columns do not match the template. "
                            + (f"Missing: {', '.join(missing)}. " if missing else "")
                            + (f"Not recognised: {', '.join(unknown)}." if unknown else ""))
    records = []
    for number, raw in enumerate(table[1:], 2):
        record = {h: _cell(v) for h, v in zip(header, raw) if h}
        if any(record.values()):
            records.append((number, record))
    if not records:
        raise HTTPException(400, "The file has no data rows")
    if len(records) > max_rows:
        raise HTTPException(400, f"Upload at most {max_rows} rows at a time")
    return records


# ---------------- Stock in ----------------
# Registered before the generic "/{key}" routes. An upload creates a draft; stock moves on finalize.
STOCK_COLS = [Col("product_code", "Code from the Products sheet", True),
              Col("batch_no", "Required for medicines"),
              Col("expiry_date", "DD-MM-YYYY or YYYY-MM-DD. Required for medicines", kind="date"),
              Col("unit", "Unit name or code. Needed only if the product has no unit yet", key="unit_id", ref="md_unit"),
              Col("quantity", "In the product's unit", True, kind="number")]


@router.get("/stock-in/template")
def stock_template(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    wb = Workbook()
    data, info, items = wb.active, wb.create_sheet("Instructions"), wb.create_sheet("Products")
    data.title = "Data"
    data.freeze_panes = "A2"
    for i, col in enumerate(STOCK_COLS, 1):
        letter = get_column_letter(i)
        head = data.cell(1, i, col.name)
        head.font = Font(bold=True, color="FFFFFF")
        head.fill = PatternFill("solid", fgColor="B45309" if col.req else "0F766E")
        data.column_dimensions[letter].width = 20
        if col.kind != "number":
            for r in range(2, stock.MAX_ITEMS + 2):
                data.cell(r, i).number_format = "@"
        if col.ref:
            names = _ref_values(db, col, None)
            if names:
                units = wb.create_sheet("Units")
                for r, v in enumerate(names, 1):
                    _put(units, r, 1, v)
                dv = DataValidation(type="list", formula1=f"=Units!$A$1:$A${len(names)}", allow_blank=True)
                dv.showErrorMessage = False
                data.add_data_validation(dv)
                dv.add(f"{letter}2:{letter}{stock.MAX_ITEMS + 1}")
    for c, (head, width) in enumerate(zip(("Column", "Required", "What to enter"), (20, 10, 60)), 1):
        info.cell(1, c, head).font = Font(bold=True)
        info.column_dimensions[get_column_letter(c)].width = width
    for r, col in enumerate(STOCK_COLS, 2):
        for c, v in enumerate((col.name, "Yes" if col.req else "", col.note), 1):
            info.cell(r, c, v)
    info.cell(len(STOCK_COLS) + 3, 1, f"One item per row, up to {stock.MAX_ITEMS}. Uploading saves a draft stock-in; "
                                      "stock increases only when you finalize it.")
    for c, (head, width) in enumerate(zip(("product_code", "name", "type", "unit"), (20, 45, 14, 14)), 1):
        items.cell(1, c, head).font = Font(bold=True)
        items.column_dimensions[get_column_letter(c)].width = width
    found = rows(db, "SELECT p.code, p.name, p.product_type, u.name AS unit FROM md_product p "
                     "LEFT JOIN md_unit u ON u.id=p.unit_id WHERE p.is_active ORDER BY p.name")
    for r, x in enumerate(found, 2):
        for c, v in enumerate(x.values(), 1):
            _put(items, r, c, v)
    if found:
        dv = DataValidation(type="list", formula1=f"=Products!$A$2:$A${len(found) + 1}", allow_blank=True)
        data.add_data_validation(dv)
        dv.add(f"A2:A{stock.MAX_ITEMS + 1}")
    return _download(wb, "stock-in")


def _stock_line(db, record, today):
    values = {}
    for col in STOCK_COLS:
        raw = record.get(col.name, "")
        if raw == "":
            if col.req:
                raise ValueError(f"{col.name} is required")
            continue
        values[col.field] = _lookup(db, col, raw, values, None) if col.ref else _convert(col, raw)
    code = values.pop("product_code")
    product = one(db, "SELECT id FROM md_product WHERE lower(code)=lower(:c) AND is_active", c=code)
    if not product:
        raise ValueError(f"product_code: '{code}' was not found among active products")
    line = stock.LineIn(product_id=product["id"], **values)
    stock._check_lines(db, [line], today)
    return line


@router.post("/stock-in")
def stock_upload(file: UploadFile = File(...), x_tenant_id: int | None = Header(default=None),
                 db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    tenant = _tenant(db, Master("Stock In", stock.StockIn, None, [], tenant=True), x_tenant_id)
    records = _records(file, STOCK_COLS, stock.MAX_ITEMS)
    today, lines, errors = date.today(), [], []
    for number, record in records:
        try:
            lines.append((number, _stock_line(db, record, today)))
        except Exception as e:  # reported per row
            errors.append({"row": number, "message": _message(e).removeprefix("Item 1: ")})
    saved = None
    if not errors:
        try:
            saved = stock.add_stock_in(stock.StockIn(items=[line for _, line in lines]), tenant, db, u)
        except HTTPException as e:  # e.g. two rows giving one batch different expiry dates ("Item n: ...")
            item, _, message = str(e.detail).partition(": ")
            if not item.startswith("Item "):
                raise
            errors.append({"row": lines[int(item[5:]) - 1][0], "message": message})
    return {"rows": len(records), "created": len(lines) if saved else 0, "errors": errors[:100], "error_count": len(errors),
            "id": saved and saved["id"], "entry_no": saved and saved["entry_no"]}


# ---------------- Template ----------------
def _ref_values(db, col, tenant):
    state = "status='Active'" if col.ref == "md_vendor" else "is_active"
    where = state + (" AND tenant_id=:t" if col.tenant else "")
    return [r["name"] for r in rows(db, f"SELECT name FROM {col.ref} WHERE {where} ORDER BY name", t=tenant)]


def _put(ws, row, column, value):
    cell = ws.cell(row=row, column=column, value=value)
    if isinstance(value, str):
        cell.data_type = "s"  # never let a stored name be read as a formula
    return cell


@router.get("/{key}/template")
def template(key: str, x_tenant_id: int | None = Header(default=None), db: Session = Depends(get_hms),
             _: CurrentUser = Depends(current_user)):
    m = _master(key)
    tenant = _tenant(db, m, x_tenant_id)
    wb = Workbook()
    data, info, lists = wb.active, wb.create_sheet("Instructions"), wb.create_sheet("Lists")
    data.title = "Data"
    data.freeze_panes = "A2"
    for c, (head, width) in enumerate(zip(("Column", "Required", "Type", "What to enter"), (26, 10, 10, 80)), 1):
        info.cell(1, c, head).font = Font(bold=True)
        info.column_dimensions[get_column_letter(c)].width = width
    list_count = 0
    for i, col in enumerate(m.cols, 1):
        letter = get_column_letter(i)
        head = data.cell(1, i, col.name)
        head.font = Font(bold=True, color="FFFFFF")
        head.fill = PatternFill("solid", fgColor="B45309" if col.req else "0F766E")
        data.column_dimensions[letter].width = max(16, len(col.name) + 4)
        if col.kind in ("text", "date"):  # keeps leading zeros and long numbers as typed
            for r in range(2, 502):
                data.cell(r, i).number_format = "@"
        values = ("Yes", "No") if col.kind == "bool" else col.choices or (_ref_values(db, col, tenant) if col.ref else ())
        if values:
            list_count += 1
            lc = get_column_letter(list_count)
            lists.cell(1, list_count, col.name).font = Font(bold=True)
            lists.column_dimensions[lc].width = 30
            for r, v in enumerate(values, 2):
                _put(lists, r, list_count, v)
            dv = DataValidation(type="list", formula1=f"=Lists!${lc}$2:${lc}${len(values) + 1}", allow_blank=True)
            dv.showErrorMessage = not col.ref  # a code may be typed instead of a name
            data.add_data_validation(dv)
            dv.add(f"{letter}2:{letter}{MAX_ROWS + 1}")
        note = col.note or ("Choose from the list" if values else "")
        for c, v in enumerate((col.name, "Yes" if col.req else "", col.kind, note), 1):
            info.cell(i + 1, c, v).alignment = Alignment(wrap_text=True, vertical="top")
    info.cell(len(m.cols) + 3, 1, "Fill the Data sheet, one record per row. Orange columns are required. "
                                  "Uploading only adds new records; if any row has an error, nothing is saved.")
    return _download(wb, key)


# ---------------- Upload ----------------
def _cell(v):
    if v is None:
        return ""
    if isinstance(v, datetime):
        return v.date().isoformat()
    if isinstance(v, date):
        return v.isoformat()
    if isinstance(v, float) and v.is_integer():
        v = int(v)
    if isinstance(v, bool):
        return "Yes" if v else "No"
    return str(v).strip()


def _read(filename: str, content: bytes):
    name = filename.lower()
    if name.endswith(".csv"):
        try:
            s = content.decode("utf-8-sig")
        except UnicodeDecodeError:
            s = content.decode("cp1252", errors="replace")
        return list(csv.reader(io.StringIO(s)))
    if name.endswith(".xlsx"):
        try:
            wb = load_workbook(io.BytesIO(content), read_only=True, data_only=True)
        except Exception:
            raise HTTPException(400, "This file could not be read as an Excel workbook")
        ws = wb["Data"] if "Data" in wb.sheetnames else wb.worksheets[0]
        return [list(r) for r in ws.iter_rows(values_only=True)]
    raise HTTPException(400, "Upload an .xlsx or .csv file")


def _convert(col, raw):
    if col.kind == "bool":
        v = raw.lower()
        if v not in ("yes", "no", "y", "n", "true", "false", "1", "0"):
            raise ValueError(f"{col.name}: enter Yes or No")
        return v in ("yes", "y", "true", "1")
    if col.kind == "date":
        for fmt in ("%Y-%m-%d", "%d-%m-%Y", "%d/%m/%Y"):
            try:
                return datetime.strptime(raw, fmt).date()
            except ValueError:
                pass
        raise ValueError(f"{col.name}: enter the date as YYYY-MM-DD")
    if col.choices:
        return next((c for c in col.choices if c.lower() == raw.lower()), raw)
    return raw  # numbers are checked by the model


def _lookup(db, col, raw, data, tenant):
    has_code = col.ref != "md_vendor_type"
    where = "(lower(trim(name))=lower(:v)" + (" OR lower(code)=lower(:v))" if has_code else ")")
    if col.tenant:
        where += " AND tenant_id=:t"
    if col.scope:
        if data.get(col.scope[1]) is None:
            raise ValueError(f"{col.name}: fill its parent column too")
        where += f" AND {col.scope[0]}=:p"
    found = rows(db, f"SELECT id FROM {col.ref} WHERE {where}", v=raw, t=tenant, p=col.scope and data.get(col.scope[1]))
    if not found:
        raise ValueError(f"{col.name}: '{raw}' was not found")
    if len(found) > 1:
        raise ValueError(f"{col.name}: more than one record is named '{raw}', enter its code instead")
    return found[0]["id"]


def _add_row(db, m, record, tenant, user):
    data, nested = dict(m.fixed), {}
    for col in m.cols:  # parents are listed before the columns that depend on them
        raw = record.get(col.name, "")
        if raw == "":
            if col.req:
                raise ValueError(f"{col.name} is required")
            continue
        value = _lookup(db, col, raw, data, tenant) if col.ref else _convert(col, raw)
        (nested.setdefault(col.group, {}) if col.group else data)[col.field] = value
    for group, value in nested.items():
        data[group] = value if group == "attributes" else [{**value, "is_primary": True}]
    body = m.model(**data)
    attrs = getattr(body, "attributes", {})
    if m.dup and one(db, m.dup, t=tenant, strength=attrs.get("strength") or "", size_spec=attrs.get("size_spec") or "",
                     **body.model_dump(exclude={"attributes", "contacts", "banking"})):
        raise ValueError("This record already exists")
    m.create(body, tenant, db, user)


def _message(e):
    if isinstance(e, ValidationError):
        return "; ".join(f"{'.'.join(str(p) for p in x['loc'])}: {x['msg']}" for x in e.errors())
    if isinstance(e, HTTPException):
        return str(e.detail)
    if isinstance(e, IntegrityError):
        return "Already exists" if "unique" in str(e.orig).lower() else "Invalid value"
    if isinstance(e, ValueError):
        return str(e)
    return "This row has a value the database does not accept (check lengths and number sizes)"


@router.post("/{key}")
def upload(key: str, file: UploadFile = File(...), x_tenant_id: int | None = Header(default=None),
           db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    # current_user has already checked the CSRF token for this POST
    m = _master(key)
    tenant = _tenant(db, m, x_tenant_id)
    records = _records(file, m.cols, MAX_ROWS)

    errors = []
    with hms_engine.connect() as conn:
        outer = conn.begin()
        for number, record in records:
            # commits inside the create functions only release a savepoint of the outer transaction
            row_db = Session(bind=conn, join_transaction_mode="create_savepoint", expire_on_commit=False)
            try:
                _add_row(row_db, m, record, tenant, u)
            except Exception as e:  # reported per row
                row_db.rollback()
                errors.append({"row": number, "message": _message(e)})
            finally:
                row_db.close()
        outer.rollback() if errors else outer.commit()
    return {"rows": len(records), "created": 0 if errors else len(records), "errors": errors[:100], "error_count": len(errors)}
