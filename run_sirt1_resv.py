# run_sirt1_resv.py
import os

import numpy as np
import matplotlib.pyplot as plt
from pysb.simulator import ScipyOdeSimulator

from sirt1_resveratrol import model

t = np.linspace(0, 5000, 500)  # seconds

doses = [0, 10, 50, 200]       # "molecules" in this toy model; treat as relative dose

plt.figure()
for d in doses:
    sim = ScipyOdeSimulator(model, tspan=t)
    result = sim.run(param_values={'RESV_0': d})
    y = result.observables

    plt.plot(t, y['SUB_DeAc'], label=f'RESV_0={d}')

plt.xlabel('time (s)')
plt.ylabel('Deacetylated substrate (SUB_DeAc)')
plt.legend()
plt.tight_layout()

plot_out = os.environ.get('PLOT_OUT', 'sirt1_resv_plot.png')
show_plot = os.environ.get('SHOW_PLOT', '0') == '1'
plt.savefig(plot_out, dpi=150)
print(f"Saved plot to {plot_out}")
if show_plot:
    plt.show()
