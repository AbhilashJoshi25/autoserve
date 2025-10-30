#!/usr/bin/env bash
set -euo pipefail

# Where to create the project
PROJECT_ROOT="${PWD}/autoserve"

# Create directories
mkdir -p "${PROJECT_ROOT}"/{scripts,src/autoserve/{planner,profiler,runner,harvester,optimizer,cost,report,utils},tests,dashboards}

# Core files
cat > "${PROJECT_ROOT}/README.md" << 'EOF'
# AutoServe: LLM Serving Optimizer (vLLM/TGI)
Given a model, hardware budget, and traffic pattern, AutoServe finds the best serving stack + knobs to maximize tokens/sec at a target QoS.
EOF

cat > "${PROJECT_ROOT}/pyproject.toml" << 'EOF'
[build-system]
requires = ["setuptools>=68", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "autoserve"
version = "0.1.0"
description = "LLM Serving Optimizer (vLLM/TGI) with profiling and tuning"
requires-python = ">=3.10"
dependencies = []

[tool.pytest.ini_options]
pythonpath = ["src"]
testpaths = ["tests"]
EOF

cat > "${PROJECT_ROOT}/requirements.txt" << 'EOF'
streamlit>=1.37
pydantic>=2.0
numpy>=1.26
pandas>=2.2
plotly>=5.20
pyyaml>=6.0
mlflow>=2.13
optuna>=3.6
docker>=7.0
requests>=2.32
EOF

cat > "${PROJECT_ROOT}/docker-compose.yaml" << 'EOF'
services:
  autoserve:
    build: .
    image: autoserve:latest
    env_file: .env
    volumes:
      - ./:/app
    ports:
      - "8501:8501"
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
EOF

cat > "${PROJECT_ROOT}/.env.example" << 'EOF'
# Copy to .env and fill in as needed
MLFLOW_TRACKING_URI=http://localhost:5000
PROMETHEUS_SCRAPE_URL=http://localhost:9090/metrics
EOF

cat > "${PROJECT_ROOT}/config.yaml" << 'EOF'
engine: vllm            # or: tgi
dtype: float16          # bf16 | float16 | int8
tensor_parallel_size: 1
kv_cache_dtype: fp16     # fp8 | fp16 | int8
max_batch_size: 32
targets:
  qos_p99_ms: 300
  throughput_tps: 100
EOF

cat > "${PROJECT_ROOT}/streamlit_app.py" << 'EOF'
import streamlit as st
st.set_page_config(page_title="AutoServe", layout="wide")
st.title("AutoServe: LLM Serving Optimizer")
st.info("Hook this UI to src/autoserve/graph.py to run end-to-end.")
EOF

# Scripts
cat > "${PROJECT_ROOT}/scripts/init_wsl_cuda.sh" << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
echo "[WSL CUDA] Checking NVIDIA runtime…"
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "nvidia-smi not found. Install NVIDIA driver with CUDA support on Windows and enable WSL GPU."
  exit 1
fi
nvidia-smi
echo "[WSL CUDA] OK"
EOF
chmod +x "${PROJECT_ROOT}/scripts/init_wsl_cuda.sh"

cat > "${PROJECT_ROOT}/scripts/pull_models.sh" << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
# Stub: pull model weights (e.g., from Hugging Face)
MODEL_NAME="${1:-Qwen/Qwen2.5-0.5B-Instruct}"
echo "Pulling model: ${MODEL_NAME} (stub)"
EOF
chmod +x "${PROJECT_ROOT}/scripts/pull_models.sh"

cat > "${PROJECT_ROOT}/scripts/run_bench.py" << 'EOF'
#!/usr/bin/env python
# Stub: run synthetic or replayed workloads against serving stack
if __name__ == "__main__":
    print("run_bench: stub")
EOF
chmod +x "${PROJECT_ROOT}/scripts/run_bench.py"

cat > "${PROJECT_ROOT}/scripts/demo_workloads.json" << 'EOF'
{
  "profile": "synthetic",
  "arrival_rate_rps": 10,
  "prompt_len_mean": 512,
  "completion_len_mean": 128
}
EOF

# Package
cat > "${PROJECT_ROOT}/src/autoserve/__init__.py" << 'EOF'
__all__ = []
EOF

cat > "${PROJECT_ROOT}/src/autoserve/schemas.py" << 'EOF'
from pydantic import BaseModel
class Workload(BaseModel):
    arrival_rate_rps: float
    prompt_len_mean: int
    completion_len_mean: int
EOF

cat > "${PROJECT_ROOT}/src/autoserve/graph.py" << 'EOF'
# Wire planner -> runner -> harvester -> optimizer -> cost -> report
def run_pipeline(config: dict):
    return {"status": "ok", "config": config}
EOF

cat > "${PROJECT_ROOT}/src/autoserve/planner/planner.py" << 'EOF'
def plan(config: dict):
    return {"grid": [{"max_batch_size": 16}, {"max_batch_size": 32}]}
EOF

cat > "${PROJECT_ROOT}/src/autoserve/profiler/workload_profiler.py" << 'EOF'
def profile(workload_cfg: dict):
    return {"trace": "stub"}
EOF

cat > "${PROJECT_ROOT}/src/autoserve/runner/runner.py" << 'EOF'
def run_one(cfg: dict):
    return {"throughput_tps": 100.0, "p99_ms": 250.0}
EOF

cat > "${PROJECT_ROOT}/src/autoserve/harvester/metrics_harvester.py" << 'EOF'
def harvest():
    return {"gpu_util": 0.75, "mem_gb": 10.2}
EOF

cat > "${PROJECT_ROOT}/src/autoserve/optimizer/optimizer.py" << 'EOF'
def pick_best(results):
    return sorted(results, key=lambda r: (-r["throughput_tps"], r["p99_ms"]))[0]
EOF

cat > "${PROJECT_ROOT}/src/autoserve/cost/cost_modeler.py" << 'EOF'
def cost_per_million_tokens(instance_hr_cost: float, tps: float) -> float:
    # naive placeholder
    return instance_hr_cost / (tps * 3600 / 1_000_000)
EOF

cat > "${PROJECT_ROOT}/src/autoserve/report/reporter.py" << 'EOF'
def emit(best_cfg: dict) -> str:
    return f"# AutoServe Report\\n\\nBest: {best_cfg}"
EOF

cat > "${PROJECT_ROOT}/src/autoserve/utils/docker_utils.py" << 'EOF'
def has_nvidia_runtime() -> bool:
    return True
EOF

cat > "${PROJECT_ROOT}/src/autoserve/utils/sys_utils.py" << 'EOF'
def cores():
    import os
    return os.cpu_count() or 1
EOF

cat > "${PROJECT_ROOT}/src/autoserve/utils/stats.py" << 'EOF'
def mean(xs):
    return sum(xs)/len(xs) if xs else 0.0
EOF

# Tests
cat > "${PROJECT_ROOT}/tests/test_profiler.py" << 'EOF'
def test_profiler_import():
    from src.autoserve.profiler.workload_profiler import profile
    assert callable(profile)
EOF

cat > "${PROJECT_ROOT}/tests/test_runner.py" << 'EOF'
def test_runner_import():
    from src.autoserve.runner.runner import run_one
    assert callable(run_one)
EOF

cat > "${PROJECT_ROOT}/tests/test_optimizer.py" << 'EOF'
def test_optimizer():
    from src.autoserve.optimizer.optimizer import pick_best
    best = pick_best([{"throughput_tps": 10, "p99_ms": 300}, {"throughput_tps": 12, "p99_ms": 350}])
    assert best["throughput_tps"] == 12
EOF

# Dashboards
touch "${PROJECT_ROOT}/dashboards/.gitkeep"

# Optional Prometheus config (commented)
cat > "${PROJECT_ROOT}/prometheus.yml" << 'EOF'
# Optional: Prometheus scrape config
global:
  scrape_interval: 5s
scrape_configs:
  - job_name: autoserve
    static_configs:
      - targets: ["localhost:8000"]
EOF

# Quality-of-life: .gitignore
cat > "${PROJECT_ROOT}/.gitignore" << 'EOF'
__pycache__/
.venv/
.env
*.pyc
dist/
build/
mlruns/
dashboards/*.tmp
EOF

echo "✅ Scaffold created at: ${PROJECT_ROOT}"
echo "Next:"
echo "  cd autoserve"
echo "  python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt"
echo "  python -m pytest -q"
