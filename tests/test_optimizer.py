def test_optimizer():
    from src.autoserve.optimizer.optimizer import pick_best
    best = pick_best([{"throughput_tps": 10, "p99_ms": 300}, {"throughput_tps": 12, "p99_ms": 350}])
    assert best["throughput_tps"] == 12
