# PySB-models

Mechanistic biochemical simulations built using **PySB (Python Systems Biology)**.

This repository currently contains a simplified rule-based model of **SIRT1 activation by resveratrol**, designed to demonstrate how allosteric activation can be implemented using PySB reaction rules.

---

## 🧬 Project Overview

This project models:

* **SIRT1** (NAD⁺-dependent deacetylase)
* **Resveratrol** (allosteric activator)
* **Acetylated substrate**
* Basal vs activated catalytic pathways

The goal is to represent enzyme activation mechanistically rather than abstractly increasing a rate constant.

This is a conceptual kinetic model for exploration and extension — not a calibrated experimental system.

---

## 📁 Repository Structure

```
PySB-models/
│
├── sirt1_resveratrol.py     # PySB model definition
├── run_sirt1_resv.py        # Simulation runner and visualization
├── run_all.sh               # End-to-end setup + run helper
├── requirements.txt
└── README.md
```

---

## ⚙️ Installation

### 1. Create a virtual environment (recommended)

```bash
python -m venv venv
source venv/bin/activate      # macOS/Linux
venv\Scripts\activate         # Windows
```

### 2. Install dependencies

```bash
pip install -r requirements.txt
```

---

## ▶️ Running the Simulation

```bash
./run_all.sh
```

What `run_all.sh` does:

* Creates/activates `./venv`
* Installs `requirements.txt`
* Checks/sets up **BioNetGen** (required by PySB)
* Runs the simulation
* Saves a plot image to `sirt1_resv_plot.png` by default

By default the script runs in non-interactive mode and saves a PNG (useful on headless/terminal environments).

To also open a plot window:

```bash
SHOW_PLOT=1 ./run_all.sh
```

To change the output filename:

```bash
PLOT_FILE=my_plot.png ./run_all.sh
```

If you want to run the simulation script directly (without setup automation):

```bash
python run_sirt1_resv.py
```

---

## 🔬 Model Description

### Species

**SIRT1(b, r)**

* `b` → substrate binding site
* `r` → resveratrol binding site

**RESV(r)**

* Allosteric activator

**SUB(b, ac)**

* `ac='Ac'` → acetylated
* `ac='DeAc'` → deacetylated

---

### Core Mechanisms

1. Resveratrol binds SIRT1 (reversible)
2. Substrate binds:

   * Basal pathway (no resveratrol bound)
   * Activated pathway (resveratrol-bound SIRT1)
3. Catalysis converts SUB(Ac) → SUB(DeAc)

Activation is modeled via:

* Increased substrate binding affinity
* Increased catalytic rate (kcat)

---

## 📈 Customization

To explore activation strength, modify these parameters in `sirt1_resveratrol.py`:

```
k_bind_on_a
k_bind_off_a
k_cat_a
```

Increasing `k_cat_a` amplifies enzymatic activation.

---

## 🚀 Extension Ideas

Future expansions may include:

* Explicit NAD⁺ dependency
* Nicotinamide (NAM) product inhibition
* Dose-response curves
* Multiple substrate classes
* SIRT1–AMPK–PGC-1α pathway integration
* Parameter fitting to experimental data

---

## 🧠 Notes

* Units are abstract (relative molecule counts and time units)
* Designed for conceptual clarity and extensibility
* Suitable as a foundation for aging pathway simulations

---

## 📚 Resources

* PySB Documentation: [https://pysb.readthedocs.io](https://pysb.readthedocs.io)
* Rule-based modeling: BioNetGen, Kappa frameworks
* Systems biology modeling approaches
