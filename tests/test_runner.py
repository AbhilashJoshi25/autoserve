def test_runner_import():
    from src.autoserve.runner.runner import run_one
    assert callable(run_one)
