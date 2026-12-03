# Configuration

Part of the `elixir-project-layout` skill. Cite rules in review findings as
`(standard: elixir-project-layout, rule: <id>)`.

- `config/config.exs` and the `dev`/`test`/`prod` files it imports run
  at build time, when code compiles or a release is assembled.
  `config/runtime.exs` runs at every start, under Mix and in a release.
  Per-deployment values go in `runtime.exs`, which starts with
  `import Config`, never calls `import_config`, and never touches `Mix`
  (use `config_env()`). Example: [reference/runtime.exs](runtime.exs).
  The generator's unconditional `PORT` read in `runtime.exs` is fine,
  though it overrides the port in `test.exs`.
  (id: `layout-config-split`; severity: important; source: `Config`; `Mix.Tasks.Release` — "Runtime configuration")

  Sub-rules:
  - `Mix` used in `runtime.exs`. The release fails to boot
    (id: `layout-config-split.mix-in-runtime`; severity: critical; kind: defect)
- Secrets (keys, passwords, database URLs) are read only in
  `runtime.exs`. A secret read in a build-time file a release evaluates
  (`config.exs`, `prod.exs`) is written into the release's `sys.config`
  and ships with the artifact. Local credentials in `dev.exs` and
  `test.exs`, as the Phoenix generator writes them, are not secrets.
  (id: `layout-runtime-secrets`; severity: critical; kind: defect; source: `Mix.Tasks.Release` — "Build-time configuration")
- `runtime.exs` refuses to boot on a required variable that is missing,
  empty or unusable (a key shorter than its consumer accepts).
  `System.fetch_env!/1` and `get_env(..) || raise` both pass an empty
  value, which a compose file's `VAR=${VAR}` yields when the host
  variable is unset; the release then starts and fails on the first
  request that needs the value. The generator's own `runtime.exs`
  needs this change. Test the production block without a release:
  `Config.Reader.read!("config/runtime.exs", env: :prod)` in an
  `async: false` test that sets and restores the variables.
  (id: `layout-runtime-required-env`; severity: critical; kind: defect; source: `System` — "fetch_env!/1"; the refusal at boot is this standard)
- An app meant only for the machine it runs on binds its endpoint to
  loopback (`ip: {127, 0, 0, 1}`); the generated `runtime.exs` binds
  all interfaces. A server, or a container behind a published port, is
  outside this rule. Loopback also needs:
  - a check of the request's Host against the expected names, or DNS
    rebinding reaches the app from a browser. Endpoint plugs do not
    cover sockets; those keep `check_origin` on.
  - Erlang distribution, which a release starts by default, on loopback
    too: `-kernel inet_dist_use_interface {127,0,0,1}` in
    `rel/vm.args.eex`, `ERL_EPMD_ADDRESS=127.0.0.1` for epmd, and
    `RELEASE_NODE=<name>@localhost`, without which `stop` and `rpc` fail
    with `noconnection`. `RELEASE_DISTRIBUTION=none` turns distribution
    off instead, except for a Windows service: `install` refuses it.
    There, set `RELEASE_NODE` before `install` and add the epmd address
    to the service entry (`layout-release-windows`).
  (id: `layout-runtime-bind-address`; severity: important; source: `Phoenix.Endpoint` — ":check_origin"; `Mix.Tasks.Release` — "Environment variables"; Erlang `kernel` — "inet_dist_use_interface"; the loopback requirement is this standard)
- Read configuration at run time with `Application.fetch_env!/2` or
  `get_env/3`, inside functions. Use `Application.compile_env/3` only
  when the value must shape compilation. A release compares each
  compile-time value with the runtime one and refuses to boot on a
  mismatch. Under `mix` nothing is checked: the code silently keeps the
  compile-time value. Keep `:validate_compile_env` at its default.
  (id: `layout-compile-env`; severity: important; source: `Application` — "Compile-time environment"; `Mix.Tasks.Release` — ":validate_compile_env")

  Sub-rules:
  - `runtime.exs` sets a key the code reads with `compile_env`. The
    release crashes at boot
    (id: `layout-compile-env.runtime-override`; severity: critical; kind: defect)
