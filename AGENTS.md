When changing software design, delegation or review instructions in
`agents/AGENTS.md`, run the live design eval before opening a PR. From
this repository root use the companion agent-skills checkout.

    python3 ~/code/agent-skills/evals/design.py --rules agents/AGENTS.md

Use the proposed skills checkout for coordinated changes. Report each case
and investigate regressions. See the suite's evals/README.md for prerequisites.
