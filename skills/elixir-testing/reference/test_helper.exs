# Mocks are defined once for the whole run, never per test (Mox docs).
Mox.defmock(MyApp.DeviceMock, for: MyApp.Device)

# Point the boundary at the mock. A project that reads the implementation
# from config can set this in config/test.exs instead.
Application.put_env(:my_app, :device, MyApp.DeviceMock)

# Tests that need real hardware or a network stay out of the default run;
# run them with `mix test --include integration` or `mix test --only integration`.
ExUnit.configure(exclude: [:integration])

ExUnit.start()
