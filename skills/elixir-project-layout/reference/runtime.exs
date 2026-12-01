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
  # fetch_env! makes a missing variable fail the boot loudly.
  secret_key_base = System.fetch_env!("SECRET_KEY_BASE")

  config :my_app, MyApp.Repo,
    url: System.fetch_env!("DATABASE_URL"),
    pool_size: String.to_integer(System.get_env("POOL_SIZE", "10"))

  config :my_app, MyAppWeb.Endpoint,
    url: [host: System.fetch_env!("PHX_HOST"), port: 443, scheme: "https"],
    secret_key_base: secret_key_base,
    server: true

  # Never set here a key the code reads with Application.compile_env:
  # a different value makes the release refuse to boot.
end
