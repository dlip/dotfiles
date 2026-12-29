## Orca coordination

Use Orca for supervised work in this checkout. Keep setup and status
free of worker launches. Before the first dispatch, load
`orca skills get orchestration` once per coordinator session. Follow the
installed guide for placement, messaging, wake-ups and recovery. If the
guide is unavailable, report that limitation before dispatch.

- Respect project routing and the active coordinator. Check selected
  providers with `orca agent installed --environment local` and their
  model IDs with `orca agent models --agent <agent> --environment local`.
  Confirm supported efforts before assigning them. Listings do not prove
  login or quota. Keep existing fallback rules and avoid silent substitutions.
- Start ready workers with their actual assignments. For concurrent
  starts use `orca skills get orchestration --reference parallel-start`.
  Use a separate temporary spec file, receipt and error log per worker.
  Treat the request as data. Use the current workspace for independent
  paths and read-only reviews. Specify permitted operations in every brief.
- Record Run, Task and Dispatch IDs, workspace, target and ownership.
  Follow each receipt's `next`. End the turn for a wake-up when directed.
  Never poll. Resume the same owner with `orchestration send` for a related
  fix within the same scope. Use fresh workers for independent reviews.
- On failure or uncertain status use
  `orca skills get orchestration --reference recovery-and-cleanup`.
  Preserve partial work and verify ownership and termination before a
  retry or reassignment. Never infer exit from silence or elapsed time.
