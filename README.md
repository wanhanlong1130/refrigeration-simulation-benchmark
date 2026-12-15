# Refrigeration simulation benchmark

**Comparing conventional and AI-generated refrigeration simulations for cycle analysis and coil design**

How often does a simulator receive the equipment that the engineer specified? This repository accompanies a 40-task comparison of direct estimates, generated Python and tool calls through the Model Context Protocol (MCP). It contains engineering briefs, numerical results and independent checks of the archived calculations. No model credentials are needed.

[Read the 40 briefs](Questions.md) · [Inspect the submitted lengths](data/geometry.csv) · [View task scores](data/tasks_scored.csv) · [Check the data guide](DATA.md)

![Tube length deviations in ten tasks and the change in ranking for a 78 m design at 34 degrees Celsius](figures/Fig3.png)

The left panel shows the difference in metres between the submitted and specified combined tube lengths. The right panel compares two calculations with the same geometry solver. In task 08 the agent allocated 39 m to the condenser and 33 m to the evaporator, leaving 6 m unused. The best of the five specified designs used 45 m and 33 m, respectively.

## Reproduce the summary

Run from this directory using Python 3.12. The first check uses the standard library alone.

```sh
python3 scripts/audit.py
```

The check reads 300 AI case rows, compares them with the two relevant references and checks the arguments in 100 solver calls. It finds 83 matching calls. Eight of ten allocation tasks returned the reference condenser length. Six matched all five requested models as well as the selected length.

| Task family | Direct answer | MCP | Generated Python |
| --- | ---: | ---: | ---: |
| Fixed cycle temperatures | 10/10 | 10/10 | 10/10 |
| Operating changes | 10/10 | 10/10 | 10/10 |
| Coil length changes | 0/10 | 10/10 | 4/10 |
| Tube allocation | 0/10 | 10/10 | 1/10 |

Counts require positive finite values for cooling capacity, electrical input and COP in every requested case. This counts numerical coverage. The geometry check is separate. Thirteen code responses reached the 4096-token output limit. The reference optimum was fourth in every allocation task, so choice accuracy alone is uninformative.

## Recalculate the simplified cycle

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python scripts/recompute_basic.py
```

The second check recalculates all 100 simplified reference rows using CoolProp. To redraw the four plots, run `Rscript scripts/figures.R` with base R and Cairo graphics. Check archived files before redrawing with `shasum -a 256 -c data.sha256`.

## What can be reproduced

The underlying experiment used the requested model identifier `deepseek-v4-flash` and returned identifier `deepseek-flash`. Each workflow received one fresh session per task. The tool workflow used the fixed-temperature model for L1 and L2 and a local Blaze Lab 0.9.2 geometry solver for L3 and L4. The simplified reference held its assumptions fixed. No exchanger equations were supplied to the code generator.

The package supports offline analysis of the recorded outputs and fresh calculation of the simplified reference. The detailed coil solver, provider identifiers for individual requests, model credentials and unpublished manuscript are excluded. It does not submit new AI requests or re-execute generated code. This is a comparison with scripted reference simulations. It does not measure human productivity or isolate the effect of the interface protocol.
