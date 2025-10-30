def pick_best(results):
    return sorted(results, key=lambda r: (-r["throughput_tps"], r["p99_ms"]))[0]
