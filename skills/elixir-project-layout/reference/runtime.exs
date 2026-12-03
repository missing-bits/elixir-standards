# config/runtime.exs — runs at start-up, in `mix` and in a release.
# Rules (Mix.Tasks.Release, "Runtime configuration"): `import Config`,
# no `import_config`, no `Mix` — Mix is absent inside a release.
import Config

# Values every environment reads at start-up, with safe defaults.
config :my_app, MyAppWeb.Endpoint,
  http: [port: String.to_integer(System.get_env("PORT", "4000"))]

if config_env() == :prod do
  # Secrets come only from the environment, read here, never in
  # config.exs/prod.exs: a build-time read is baked into sys.config.
  # A missing or empty variable fails the boot: fetch_env! alone
  # accepts "", which compose's VAR=${VAR} yields for an unset variable.
  required = fn name ->
    case System.get_env(name) do
      value when value not in [nil, ""] -> value
      _ -> raise "environment variable #{name} is missing or empty"
    end
  end

  secret_key_base = required.("SECRET_KEY_BASE")

  if byte_size(secret_key_base) < 64 do
    raise "SECRET_KEY_BASE must be at least 64 bytes"
  end

  config :my_app, MyApp.Repo,
    url: required.("DATABASE_URL"),
    pool_size: String.to_integer(System.get_env("POOL_SIZE", "10"))

  config :my_app, MyAppWeb.Endpoint,
    url: [host: required.("PHX_HOST"), port: 443, scheme: "https"],
    secret_key_base: secret_key_base,
    server: true

  # Never set here a key the code reads with Application.compile_env:
  # a different value makes the release refuse to boot.
end
