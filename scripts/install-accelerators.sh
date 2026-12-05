#!/usr/bin/env bash
set -euo pipefail

VENV_PY="/opt/comfy-venv/bin/python"
CONSTRAINTS="/opt/torch-constraints.txt"
export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda}"
export PATH="${CUDA_HOME}/bin:${PATH}"
# Target BOTH RTX 4090 (sm_89) and RTX 5090 (sm_120) without sm_90 wgmma conflict
export TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST:-8.9;12.0}"
export EXT_PARALLEL="${EXT_PARALLEL:-1}"
export MAX_JOBS="${MAX_JOBS:-2}"

echo "=== [accelerators] Environment check ==="
nvcc --version
"$VENV_PY" -c "import torch, triton; print('torch:', torch.__version__, 'cuda:', torch.version.cuda, 'triton:', triton.__version__)"
echo "TORCH_CUDA_ARCH_LIST=${TORCH_CUDA_ARCH_LIST} EXT_PARALLEL=${EXT_PARALLEL} MAX_JOBS=${MAX_JOBS}"

echo "=== [1/2] Building SageAttention 2.2.0+ (sm_89 RTX 4090 + sm_120 RTX 5090) ==="
rm -rf /tmp/SageAttention
git clone --depth 1 https://github.com/thu-ml/SageAttention.git /tmp/SageAttention

# Cap nvcc internal threads from 8 -> 2 so 16GB CI runners never OOM
"$VENV_PY" - << 'PYEOF'
from pathlib import Path
p = Path("/tmp/SageAttention/setup.py")
txt = p.read_text(encoding="utf-8")
if '"--threads=8"' in txt:
    txt = txt.replace('"--threads=8"', '"--threads=2"')
    p.write_text(txt, encoding="utf-8")
    print("Patched SageAttention/setup.py: --threads=8 -> --threads=2")
PYEOF

uv pip install --python "$VENV_PY" --no-cache --no-build-isolation --no-deps /tmp/SageAttention
rm -rf /tmp/SageAttention

echo "=== Verifying SageAttention 2 compiled extensions ==="
find /opt/comfy-venv/lib -path '*/sageattention/*.so' -print
"$VENV_PY" -c "import sageattention; print('sageattention imported OK:', sageattention.__file__)"

echo "=== [2/2] Installing Nunchaku (SVDQuant FP4/INT4 for 4090/5090) ==="
TORCH_MM="$("$VENV_PY" -c "import torch; p=torch.__version__.split('+')[0].split('.'); print(f'{p[0]}.{p[1]}')")"
NUNCHAKU_VER="${NUNCHAKU_VER:-1.2.1}"
NUNCHAKU_WHL="https://github.com/nunchaku-tech/nunchaku/releases/download/v${NUNCHAKU_VER}/nunchaku-${NUNCHAKU_VER}+cu12.8torch${TORCH_MM}-cp312-cp312-linux_x86_64.whl"
echo "Checking Nunchaku wheel: ${NUNCHAKU_WHL}"
if curl -fsIL "${NUNCHAKU_WHL}" >/dev/null 2>&1; then
    uv pip install --python "$VENV_PY" --no-cache --no-deps "${NUNCHAKU_WHL}"
    echo "[OK] Installed Nunchaku ${NUNCHAKU_VER} for cu12.8 + torch ${TORCH_MM}"
else
    echo "[WARN] No prebuilt Nunchaku wheel found for torch ${TORCH_MM}; skipping"
fi

echo "=== Updating /opt/torch-constraints.txt to protect accelerators ==="
uv pip freeze --python "$VENV_PY" \
    | grep -iE '^(torch|torchvision|torchaudio|comfy-kitchen|triton|sageattention|nunchaku)==' \
    > "$CONSTRAINTS"
cat "$CONSTRAINTS"
