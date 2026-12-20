class_name VolumeFormat
## Volumes in the style guide's voice: "750 ml" under a litre; litres with at
## most two decimals above: "47.78 L", "200.9 L", "100 L".


static func text(ml: float) -> String:
	if absf(ml) < 1000.0:
		return "%d ml" % roundi(ml)
	var litres := "%.2f" % (ml / 1000.0)
	litres = litres.rstrip("0").rstrip(".")
	return litres + " L"
