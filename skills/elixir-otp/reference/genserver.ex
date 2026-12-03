# One GenServer per connected device: client API and callbacks in one
# module, Registry naming, no blocking work in init/1, periodic polling
# with Process.send_after/3 (next tick scheduled only after the poll ends,
# so polls never overlap), and slow I/O kept out of the callbacks.
#
# Wiring in lib/my_app/application.ex (order matters: dependencies first;
# children stop in reverse order):
#
#     children = [
#       MyApp.Repo,
#       {Registry, keys: :unique, name: MyApp.DeviceRegistry},
#       {Task.Supervisor, name: MyApp.TaskSupervisor},
#       {DynamicSupervisor, name: MyApp.DeviceSupervisor},
#       MyAppWeb.Endpoint
#     ]
#
#     Supervisor.start_link(children, strategy: :one_for_one, name: MyApp.Supervisor)
defmodule MyApp.Devices.Poller do
  use GenServer
  require Logger

  @poll_every :timer.seconds(30)
  @max_backoff :timer.minutes(5)

  # --- client API: the only way the rest of the app talks to the process ---

  def start(device_id) do
    case DynamicSupervisor.start_child(MyApp.DeviceSupervisor, {__MODULE__, device_id}) do
      {:ok, pid} -> {:ok, pid}
      {:error, {:already_started, pid}} -> {:ok, pid}
      other -> other
    end
  end

  def start_link(device_id) do
    GenServer.start_link(__MODULE__, device_id, name: via(device_id))
  end

  def last_reading(device_id), do: GenServer.call(via(device_id), :last_reading)

  # String or integer keys: never String.to_atom/1 for a process name.
  defp via(device_id), do: {:via, Registry, {MyApp.DeviceRegistry, device_id}}

  # --- callbacks ---

  @impl true
  def init(device_id) do
    # Return at once; connecting here would block the supervisor's start-up.
    state = %{device_id: device_id, reading: nil, task: nil, failures: 0}
    {:ok, state, {:continue, :poll}}
  end

  @impl true
  def handle_continue(:poll, state), do: {:noreply, start_poll(state)}

  @impl true
  def handle_call(:last_reading, _from, state), do: {:reply, state.reading, state}

  @impl true
  def handle_info(:poll, state), do: {:noreply, start_poll(state)}

  # The task finished. An expected device failure is a value, not a crash.
  def handle_info({ref, result}, %{task: %Task{ref: ref}} = state) do
    Process.demonitor(ref, [:flush])

    case result do
      {:ok, reading} ->
        schedule(@poll_every)
        {:noreply, %{state | reading: reading, task: nil, failures: 0}}

      {:error, reason} ->
        Logger.warning("device #{state.device_id} poll failed: #{inspect(reason)}")
        {:noreply, retry_later(state)}
    end
  end

  # The task itself crashed; async_nolink keeps this process alive.
  def handle_info({:DOWN, ref, :process, _pid, reason}, %{task: %Task{ref: ref}} = state) do
    Logger.error("device #{state.device_id} poll crashed: #{inspect(reason)}")
    {:noreply, retry_later(state)}
  end

  defp start_poll(state) do
    id = state.device_id
    task = Task.Supervisor.async_nolink(MyApp.TaskSupervisor, fn -> MyApp.Devices.read(id) end)
    %{state | task: task}
  end

  defp retry_later(state) do
    failures = state.failures + 1
    schedule(min(@poll_every * 2 ** failures, @max_backoff))
    %{state | task: nil, failures: failures}
  end

  defp schedule(ms), do: Process.send_after(self(), :poll, ms)
end
