# lib/my_app/poller.ex  ->  test/my_app/poller_test.exs
#
# Assumed code: MyApp.Device is a behaviour (read_temperature/1) with the
# real client MyApp.Device.HTTP; MyApp.Poller is a GenServer that calls
# MyApp.Device.impl() and sends {:reading, id, result} to its subscriber.
defmodule MyApp.PollerTest do
  # No global state is touched: the mock is process-scoped, the poller is
  # started per test and has no registered name.
  use ExUnit.Case, async: true

  import Mox

  alias MyApp.{DeviceMock, Poller}

  # Runs the @doc examples of MyApp.Poller as tests.
  doctest MyApp.Poller

  # Fails the test when an `expect` was set but never called.
  setup :verify_on_exit!

  setup do
    poller = start_supervised!({Poller, id: "sensor-1", notify: self()})
    %{poller: poller}
  end

  describe "poll/1" do
    test "reports a successful reading to the subscriber", %{poller: poller} do
      expect(DeviceMock, :read_temperature, fn "sensor-1" -> {:ok, 21.5} end)

      assert {:ok, 21.5} = Poller.poll(poller)
      assert_receive {:reading, "sensor-1", {:ok, 21.5}}
    end

    test "passes a device error through instead of crashing", %{poller: poller} do
      expect(DeviceMock, :read_temperature, fn _id -> {:error, :timeout} end)

      assert {:error, :timeout} = Poller.poll(poller)
      assert_receive {:reading, "sensor-1", {:error, :timeout}}
      assert Process.alive?(poller)
    end
  end

  describe "MyApp.Device.HTTP against a real device" do
    # Excluded by test_helper.exs; needs the device reachable.
    @describetag :integration

    test "reads a plausible temperature" do
      assert {:ok, celsius} = MyApp.Device.HTTP.read_temperature("sensor-1")
      assert celsius > -40 and celsius < 85
    end
  end
end
