class_name FluidShare
## Shares whole millilitres fairly between several takers, each with a limit.


## Splits up to [param total] between takers with the given [param limits]:
## everyone gets an equal share, no one more than their limit, and what a
## taker can't use goes to the others. Returns one part per limit; the parts
## add up to the smaller of [param total] and the sum of the limits. Odd
## millilitres go to the earliest takers, so the result is deterministic.
static func split(total: int, limits: Array[int]) -> Array[int]:
	var parts: Array[int] = []
	parts.resize(limits.size())
	parts.fill(0)
	var remaining := total
	var open: Array[int] = []
	for i in limits.size():
		if limits[i] > 0:
			open.append(i)
	while remaining > 0 and not open.is_empty():
		var share := remaining / open.size()
		if share == 0:
			for i in open.slice(0, remaining):
				parts[i] += 1
			break
		var still_open: Array[int] = []
		for i in open:
			var given := mini(share, limits[i] - parts[i])
			parts[i] += given
			remaining -= given
			if parts[i] < limits[i]:
				still_open.append(i)
		open = still_open
	return parts


static func sum(values: Array[int]) -> int:
	var result := 0
	for value in values:
		result += value
	return result
