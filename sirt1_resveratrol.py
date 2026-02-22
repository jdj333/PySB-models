# sirt1_resveratrol.py
from pysb import Model, Monomer, Parameter, Initial, Rule, Observable

Model()

# --- Species ---
Monomer('SIRT1', ['b', 'r'])                 # b: substrate binding site, r: resveratrol site
Monomer('RESV', ['r'])                       # resveratrol
Monomer('SUB', ['b', 'ac'], {'ac': ['Ac', 'DeAc']})  # generic acetylated substrate

# --- Parameters (edit these freely) ---
Parameter('SIRT1_0', 100)
Parameter('SUB_0', 200)
Parameter('RESV_0', 0)  # set dose in run script by overriding this

# Resveratrol binding (SIRT1 + RESV <-> SIRT1:RESV)
Parameter('k_resv_on',  1e-3)
Parameter('k_resv_off', 1e-2)

# Basal substrate binding (SIRT1 + SUB_Ac <-> SIRT1:SUB_Ac)
Parameter('k_bind_on',  1e-3)
Parameter('k_bind_off', 1e-2)

# Activated substrate binding when RESV is bound (tighter binding example)
Parameter('k_bind_on_a',  5e-3)
Parameter('k_bind_off_a', 5e-3)

# Catalysis (SIRT1:SUB_Ac -> SIRT1 + SUB_DeAc)
Parameter('k_cat',   1e-2)
Parameter('k_cat_a', 5e-2)  # faster catalysis when RESV-bound (example)

# --- Initial conditions ---
Initial(SIRT1(b=None, r=None), SIRT1_0)
Initial(SUB(b=None, ac='Ac'), SUB_0)
Initial(RESV(r=None), RESV_0)

# --- Rules ---
# 1) Resveratrol binds SIRT1 allosterically
Rule('resv_bind',
     SIRT1(r=None, b=None) + RESV(r=None) |
     SIRT1(r=1, b=None) % RESV(r=1),
     k_resv_on, k_resv_off)

# 2) Basal substrate binding (only when RESV not bound)
Rule('substrate_bind_basal',
     SIRT1(r=None, b=None) + SUB(ac='Ac', b=None) |
     SIRT1(r=None, b=1) % SUB(ac='Ac', b=1),
     k_bind_on, k_bind_off)

# 3) Activated substrate binding (when RESV already bound)
Rule('substrate_bind_activated',
     SIRT1(r=1, b=None) % RESV(r=1) + SUB(ac='Ac', b=None) |
     SIRT1(r=1, b=2) % RESV(r=1) % SUB(ac='Ac', b=2),
     k_bind_on_a, k_bind_off_a)

# 4) Basal catalysis
Rule('catalysis_basal',
     SIRT1(r=None, b=1) % SUB(ac='Ac', b=1) >>
     SIRT1(r=None, b=None) + SUB(ac='DeAc', b=None),
     k_cat)

# 5) Activated catalysis (RESV-bound)
Rule('catalysis_activated',
     SIRT1(r=1, b=2) % RESV(r=1) % SUB(ac='Ac', b=2) >>
     SIRT1(r=1, b=None) % RESV(r=1) + SUB(ac='DeAc', b=None),
     k_cat_a)

# --- Observables ---
Observable('SIRT1_free', SIRT1(b=None, r=None))
Observable('SIRT1_RESV', SIRT1(r=1) % RESV(r=1))
Observable('SUB_Ac',     SUB(ac='Ac'))
Observable('SUB_DeAc',   SUB(ac='DeAc'))
Observable('Complex_basal', SIRT1(r=None, b=1) % SUB(ac='Ac', b=1))
Observable('Complex_act',   SIRT1(r=1, b=2) % RESV(r=1) % SUB(ac='Ac', b=2))