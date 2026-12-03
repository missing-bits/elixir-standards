# Releases

Part of the `elixir-project-layout` skill. Cite rules in review findings as
`(standard: elixir-project-layout, rule: <id>)`.

- Build the release with `MIX_ENV=prod mix release` on a host with the
  target's architecture, OS and ABI. In practice, build on the target OS:
  NIFs are compiled for the host, and ERTS is included by default.
  A release built on Linux does not run on Windows, and a Windows target
  also needs the Microsoft Visual C++ Runtime. Keep `include_erts: true`;
  `false` requires the exact same ERTS on the target. Example:
  [reference/mix.exs](mix.exs).
  (id: `layout-release-target`; severity: critical; kind: defect; source: `Mix.Tasks.Release` — "Requirements", ":include_erts")
- Windows releases:
  - Start scripts are `bin/<name>.bat`; environment set-up goes in
    `rel/env.bat.eex`, and every change to `rel/env.sh.eex` gets its
    twin there (`mix release.init` creates both).
  - `bin/<name> install` registers a Windows service through `erlsrv`.
    It must run as administrator, needs distribution enabled, and leaves
    the service stopped; start and stop it with
    `erts-<vsn>\bin\erlsrv.exe`.
  - The service starts the VM without `env.bat`, and the service entry
    stores only the `RELEASE_*` variables. Variables that `runtime.exs`
    reads come from the service's own environment:
    `erlsrv.exe set <service> -env NAME=value`. `erlsrv.exe list
    <service>` prints them, secrets included. Re-run `install` after a
    `RELEASE_*` value changes.
  - The service ignores `RELEASE_VM_ARGS` and reads the release's own
    `vm.args`, so VM options go in `rel/vm.args.eex`.
  (id: `layout-release-windows`; severity: important; source: `Mix.Tasks.Release` — "Services mode (Windows)", "vm.args and env.sh (env.bat)"; service environment checked on Windows 11 with OTP 29)
- A custom release command is a function run with
  `bin/<name> eval "MyApp.Release.task()"`. `eval` loads the
  application without starting it, so the function starts what it needs
  itself (`Application.ensure_all_started/1`, or the Repo as
  `Ecto.Migrator.with_repo/2` does). A wrapper script passes its
  argument through an environment variable the function reads, never
  interpolated into the evaluated source.
  (id: `layout-release-eval`; severity: important; source: `Mix.Tasks.Release` — "One-off commands (eval and rpc)"; the argument rule is this standard)

  Sub-rules:
  - a script argument interpolated into the `eval` source. The caller
    runs arbitrary Elixir in the release
    (id: `layout-release-eval.interpolated-arg`; severity: critical; kind: hardening)
