#!/usr/bin/env bash
set -euo pipefail

# -----------------------------------------------------------------------------
# PySB-models: run everything start-to-finish
# -----------------------------------------------------------------------------
# - Creates/uses a Python virtual environment in ./venv
# - Installs requirements.txt
# - Verifies expected project files exist
# - Runs the simulation script
# -----------------------------------------------------------------------------

REPO_NAME="PySB-models"
VENV_DIR="venv"
PYTHON_BIN="${PYTHON_BIN:-python3}"
PLOT_FILE="${PLOT_FILE:-sirt1_resv_plot.png}"
CACHE_DIR="${CACHE_DIR:-.cache}"

MODEL_FILE="sirt1_resveratrol.py"
RUN_FILE="run_sirt1_resv.py"
REQ_FILE="requirements.txt"

echo "==> ${REPO_NAME}: start-to-finish runner"

# 1) Basic checks
echo "==> Checking required files..."
for f in "$MODEL_FILE" "$RUN_FILE" "$REQ_FILE"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: Missing required file: $f"
    echo "Make sure you're running this from the repo root."
    exit 1
  fi
done

# 2) Ensure Python exists
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "ERROR: '$PYTHON_BIN' not found. Install Python 3 or set PYTHON_BIN."
  echo "Example: PYTHON_BIN=python ./run_all.sh"
  exit 1
fi

# 3) Create venv if needed
if [[ ! -d "$VENV_DIR" ]]; then
  echo "==> Creating virtual environment: ./${VENV_DIR}"
  "$PYTHON_BIN" -m venv "$VENV_DIR"
else
  echo "==> Using existing virtual environment: ./${VENV_DIR}"
fi

# 4) Activate venv (cross-platform-ish)
echo "==> Activating virtual environment..."
if [[ -f "${VENV_DIR}/bin/activate" ]]; then
  # macOS/Linux
  # shellcheck disable=SC1091
  source "${VENV_DIR}/bin/activate"
elif [[ -f "${VENV_DIR}/Scripts/activate" ]]; then
  # Git Bash / MSYS / Cygwin on Windows
  # shellcheck disable=SC1091
  source "${VENV_DIR}/Scripts/activate"
else
  echo "ERROR: Could not find venv activate script in ${VENV_DIR}"
  exit 1
fi

# 4b) Configure local writable cache dirs for Matplotlib/fontconfig
mkdir -p "${CACHE_DIR}/matplotlib" "${CACHE_DIR}/fontconfig"
export MPLCONFIGDIR="${CACHE_DIR}/matplotlib"
export XDG_CACHE_HOME="${CACHE_DIR}"

# 5) Upgrade pip tooling
echo "==> Upgrading pip/setuptools/wheel..."
python -m pip install --upgrade pip setuptools wheel

# 6) Install dependencies
echo "==> Installing requirements..."
pip install -r "$REQ_FILE"

# 7) Ensure BioNetGen is available for PySB
echo "==> Checking BioNetGen availability..."
if [[ -z "${BNGPATH:-}" ]]; then
  for candidate in "/opt/homebrew/share/BioNetGen" "${HOME}/BioNetGen"; do
    if [[ -d "${candidate}" && -f "${candidate}/BNG2.pl" ]]; then
      export BNGPATH="${candidate}"
      echo "==> Found BioNetGen at ${BNGPATH}"
      break
    fi
  done
fi

if python - <<'PY' >/dev/null 2>&1
import pysb.pathfinder as pf
pf.get_path('bng')
print("OK: BioNetGen already available")
PY
then
  echo "OK: BioNetGen available"
else
  echo "==> BioNetGen not found; installing Python package: bionetgen"
  if ! pip install bionetgen; then
    echo "ERROR: Failed to install bionetgen from pip."
    echo "Install BioNetGen manually, then rerun this script."
    echo "Examples:"
    echo "  brew install bionetgen"
    echo "  conda install -c alubbock bionetgen"
    exit 1
  fi

  if ! BNG_DIR="$(
    find "${PWD}/${VENV_DIR}/lib" -type f -name BNG2.pl 2>/dev/null \
      | awk '
        /\/bng-mac/ || /\/bng-osx/ || /\/bng-darwin/ {print; exit}
        /\/bng-linux/ && !linux {linux=$0}
        !first {first=$0}
        END {
          if (linux) print linux
          else if (first) print first
        }' \
      | xargs -I{} dirname "{}"
  )"; then
    echo "ERROR: Installed bionetgen, but could not locate BNG2.pl"
    echo "Try setting BNGPATH manually and rerun."
    echo "Example: export BNGPATH=/opt/homebrew/share/BioNetGen"
    exit 1
  fi

  if [[ -z "${BNG_DIR}" ]]; then
    echo "ERROR: Installed bionetgen, but could not locate BNG2.pl"
    exit 1
  fi

  export BNGPATH="${BNG_DIR}"
fi

if [[ -n "${BNGPATH:-}" ]]; then
  echo "==> Using BNGPATH=${BNGPATH}"
fi

python - <<'PY'
import pysb.pathfinder as pf
print("BioNetGen:", pf.get_path('bng'))
PY

# 8) Quick import sanity check (fail fast if environment is broken)
echo "==> Sanity-checking imports..."
python - <<'PY'
import sys
import numpy, scipy, matplotlib, sympy, networkx
import pysb
from pysb.simulator import ScipyOdeSimulator
print("OK: imports successful")
print("Python:", sys.version.split()[0])
print("PySB:", pysb.__version__)
PY

# 9) Run the simulation
echo "==> Running simulation: ${RUN_FILE}"
SHOW_PLOT="${SHOW_PLOT:-0}"
if [[ "${SHOW_PLOT}" == "1" ]]; then
  PLOT_OUT="${PLOT_FILE}" SHOW_PLOT="${SHOW_PLOT}" python "$RUN_FILE"
else
  MPLBACKEND=Agg PLOT_OUT="${PLOT_FILE}" SHOW_PLOT="${SHOW_PLOT}" python "$RUN_FILE"
fi

echo "==> Done."
echo "Plot saved to: ${PLOT_FILE}"
echo "To also open a window, rerun with: SHOW_PLOT=1 ./run_all.sh"
