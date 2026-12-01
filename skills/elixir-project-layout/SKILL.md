---
name: elixir-project-layout
description: Use when creating or restructuring a Mix project, or reviewing changes to its structure — lib/ layout and module paths, dependencies and mix.lock, Elixir/OTP version pins, config files and compile-time vs runtime configuration, and building releases, Windows releases included.
---

# Elixir project layout

Cite rules in review findings as
`(standard: elixir-project-layout, rule: <id>)`. Language idioms belong
to elixir-code-style, application start-up to elixir-otp, the Ecto
adapter choice to elixir-ecto, and contexts as the web/domain boundary
to elixir-phoenix.

## Structure and boundaries

- Each module lives under `lib/<app>/` in the snake_case file path of
  its name: `MyApp.Orders.Invoice` in `lib/my_app/orders/invoice.ex`.
  The compiler does not check it, so review does.
  (id: `layout-module-path`; severity: minor; source: Elixir docs — "Naming conventions")
- Dependencies between modules, and between Mix projects, point one way.
  An xref cycle (`mix xref graph --format cycles`) is a boundary bug.
  (id: `layout-dep-direction`; severity: important; source: `mix xref`; the one-way rule is this standard)

## Dependencies

- A dev or test tool (Credo, Dialyxir) is declared with
  `only: [:dev, :test], runtime: false`, so the release leaves it out.
  (id: `layout-dev-deps`; severity: minor; source: `mix deps` — ":only", ":runtime")

  Sub-rules:
  - `runtime: false` or `only:` on a library the code calls at run
    time. The release omits it, and the first call crashes in production
    (id: `layout-dev-deps.runtime-lib`; severity: critical; kind: defect)
- `mix.lock` is committed and changes in the same commit as the
  `mix.exs` change that caused it. CI runs `mix deps.get --check-locked`
  and `mix deps.unlock --check-unused`; both fail on a lock that does
  not match `mix.exs`.
  (id: `layout-lockfile`; severity: important; source: `mix deps.get`, `mix deps.unlock`; committing the lock is this standard)

## Toolchain versions

When the project uses mise, `mise.toml` pins exact Elixir and Erlang
versions, and the `elixir:` requirement in `mix.exs` accepts the pinned
Elixir. Mix refuses to run a project whose requirement excludes the
running Elixir. The pinned OTP is also the ERTS a release ships.
(id: `layout-toolchain-pin`; severity: important; source: `Mix.Tasks.Release` — ":include_erts"; the mise pin is this standard)

## Quality gate

- `mix.exs` defines one alias, `precommit`, that developers and CI both
  run: `compile --warnings-as-errors`, `deps.unlock --check-unused`,
  `format --check-formatted`, `credo --strict`, `test`. `cli/0` sets
  `preferred_envs: [precommit: :test]`, so the alias runs in the test
  environment.
  (id: `layout-precommit`; severity: minor; source: `Mix.Project` — "CLI configuration"; the single gate is this standard)

## Configuration

- `config/config.exs` and the `dev`/`test`/`prod` files it imports run
  at build time, when code compiles or a release is assembled.
  `config/runtime.exs` runs at every start, under Mix and in a release.
  Per-deployment values go in `runtime.exs`, which starts with
  `import Config`, never calls `import_config`, and never touches `Mix`
  (use `config_env()`). Example: [reference/runtime.exs](reference/runtime.exs).
  (id: `layout-config-split`; severity: important; source: `Config`; `Mix.Tasks.Release` — "Runtime configuration")

  Sub-rules:
  - `Mix` used in `runtime.exs`. The release fails to boot
    (id: `layout-config-split.mix-in-runtime`; severity: critical; kind: defect)
- Secrets (keys, passwords, database URLs) are read only in
  `runtime.exs`, with `System.fetch_env!/1`. A secret read in a
  build-time file is written into the release's `sys.config`, and it
  ships with the artifact. `runtime.exs` also rejects a secret that is
  too short, raising a message that says how to generate one, so a bad
  deploy fails at boot.
  (id: `layout-runtime-secrets`; severity: critical; kind: defect; source: `Mix.Tasks.Release` — "Build-time configuration")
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

## Releases

- Build the release with `MIX_ENV=prod mix release` on a host with the
  target's architecture, OS and ABI. In practice, build on the target OS:
  NIFs are compiled for the host, and ERTS is included by default.
  A release built on Linux does not run on Windows, and a Windows target
  also needs the Microsoft Visual C++ Runtime. Keep `include_erts: true`;
  `false` requires the exact same ERTS on the target. Example:
  [reference/mix.exs](reference/mix.exs).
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
    reads come from the service's own environment. Re-run `install`
    after a `RELEASE_*` value changes.
  (id: `layout-release-windows`; severity: important; source: `Mix.Tasks.Release` — "Services mode (Windows)", "vm.args and env.sh (env.bat)"; service environment read from the generated `bin/<name>.bat`)
