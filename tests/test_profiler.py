def test_profiler_import():
    from src.autoserve.profiler.workload_profiler import profile
    assert callable(profile)
