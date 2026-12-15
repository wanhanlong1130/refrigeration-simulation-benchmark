# Data guide

All paths below are relative to `data/`. Task IDs use the level and task number, for example L4_08. A leading B, C or D identifies the direct answer, MCP or generated Python workflow. Case numbers start at 1. All programs were run with one fresh conversation per task and workflow, temperature zero, thinking disabled and 4096 output tokens per response. There were 120 conversations and 160 API responses. C had one relevant tool and up to one more response than the number of cases. The client limited tool invocations to two more than the case count. Each C session used two model responses in practice.

| File | Contents |
| --- | --- |
| tasks.csv, messages.json | Engineering requests and all 120 user prompts. See tool_schemas.json for the two tool definitions. |
| targets.json, calls.json | Specified inputs, submitted function arguments and returned metrics with provider identifiers removed. |
| reference.csv | A2 simplified model for all 100 cases. A1 detailed model for 70 coil cases. L1 and L2 use A2 as the primary reference. L3 and L4 use A1. |
| cases_scored.csv | 300 rows, including cases without numbers. The signed percent difference is 100 times the ratio of reported to reference value minus 100. |
| tasks_scored.csv, summary.csv | Task scores and group means. For each metric take the mean absolute percentage difference within each complete task, then the unweighted mean across complete tasks. Blank values are unavailable. The length status means response truncation. |
| mcp_audit.csv, geometry.csv | Tool checks and 50 tube allocation comparisons. Lengths are in metres. The evaporator has 84 tubes and condenser 30. Positive deviation indicates excess tubing. |
| paired_baselines.csv | Signed deviations of the simplified reference from the detailed reference. |
| posthoc_grid.csv, posthoc_rpm.csv | Post hoc 1 m grids and speed-factor diagnostics. Neither changes primary scores. |
| versions.json | Environment recorded during original execution. |

Cooling is gross evaporator duty in kW. Power is compressor electrical input in kW. COP is their ratio. Temperatures are in degrees Celsius, differences in K, pressure drops in kPa. A2 assumes effective conductances of 10 and 12 W per metre per kelvin in the evaporator and condenser, respectively. The solver assumes dry coils. The physical geometry inputs are fully stated in the task descriptions for the two coil families, subject to the fixed simulator defaults described in the study. Model-specific correlation choices were left to the code generator.

A length match uses either an absolute tolerance of 0.00001 m or a relative tolerance of 0.00001. The audit compares both reconstructed lengths with their targets. In this archive, calls were made in the requested order. An exact choice match by itself does not certify feasibility. The design objective was cooling COP alone, with the total active straight length fixed and no minimum capacity.
