"""Line price: quantity x unit price, less discount, with GST either inside the price or added on top."""
from decimal import ROUND_HALF_UP, Decimal


def _d(v) -> Decimal:
    return Decimal(str(v or 0))


def _paise(v: Decimal) -> Decimal:
    return v.quantize(Decimal("0.01"), ROUND_HALF_UP)


def price_line(quantity, rate, discount_percent, gst_rate, gst_inclusive: bool) -> dict:
    gross = _paise(_d(quantity) * _d(rate))
    after = gross - _paise(gross * _d(discount_percent) / 100)
    if gst_inclusive:
        taxable = _paise(after * 100 / (100 + _d(gst_rate)))
        gst, net = after - taxable, after
    else:
        taxable = after
        gst = _paise(after * _d(gst_rate) / 100)
        net = taxable + gst
    return dict(taxable_amount=taxable, gst_amount=gst, net_amount=net)
