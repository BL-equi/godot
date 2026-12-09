class_name FuzzyController
extends RefCounted

func trimf(x: float, a: float, b: float, c: float) -> float:
	if x <= a or x >= c:
		return 0.0
	if x <= b:
		return (x - a) / (b - a) if b > a else 1.0
	return (c - x) / (c - b) if c > b else 1.0

func compute(distance: float, energy: float) -> float:
	distance = clamp(distance, 0.0, 400.0)
	energy = clamp(energy, 0.0, 1.0)

	var near := trimf(distance, 0.0, 0.0, 80.0)
	var mid  := trimf(distance, 40.0, 150.0, 260.0)
	var far  := trimf(distance, 200.0, 400.0, 400.0)

	var low_e  := trimf(energy, 0.0, 0.0, 0.5)
	var high_e := trimf(energy, 0.4, 1.0, 1.0)

	var rules := [
		[min(far, high_e), 1.5],
		[min(mid, high_e), 1.1],
		[min(near, high_e), 0.8],
		[min(far, low_e), 0.7],
		[min(mid, low_e), 0.45],
		[min(near, low_e), 0.2],
	]

	var num := 0.0
	var den := 0.0
	for r in rules:
		num += r[0] * r[1]
		den += r[0]
	return num / den if den > 0.0 else 0.5
