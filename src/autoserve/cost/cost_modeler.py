def cost_per_million_tokens(instance_hr_cost: float, tps: float) -> float:
    # naive placeholder
    return instance_hr_cost / (tps * 3600 / 1_000_000)
