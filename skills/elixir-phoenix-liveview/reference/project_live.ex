# Router (excerpt). The plug pipeline guards the HTTP request; the
# on_mount hook guards every mount, including live navigation, which
# skips the pipeline.
#
#   scope "/", MyAppWeb do
#     pipe_through [:browser, :require_authenticated_user]
#
#     live_session :app, on_mount: {MyAppWeb.UserAuth, :require_user} do
#       live "/projects/:id", ProjectLive
#     end
#   end
#
# Assumed code: MyApp.Accounts and MyApp.Projects are contexts.
# Projects.fetch_project/2 casts the id and scopes the lookup to the
# user; create_task/3 and delete_task/2 authorize the user and return
# {:ok, task} | {:error, reason}.
defmodule MyAppWeb.UserAuth do
  use MyAppWeb, :verified_routes

  import Phoenix.Component, only: [assign_new: 3]
  import Phoenix.LiveView, only: [redirect: 2]

  alias MyApp.Accounts

  def on_mount(:require_user, _params, session, socket) do
    socket =
      assign_new(socket, :current_user, fn ->
        Accounts.get_user_by_session_token(session["user_token"])
      end)

    if socket.assigns.current_user do
      {:cont, socket}
    else
      {:halt, redirect(socket, to: ~p"/login")}
    end
  end
end

defmodule MyAppWeb.ProjectLive do
  use MyAppWeb, :live_view

  alias MyApp.Projects

  @statuses ~w(open done)

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Projects.fetch_project(socket.assigns.current_user, id) do
      {:ok, project} ->
        # mount/3 runs for the HTTP render and again for the socket:
        # subscribe only in the process that will receive the messages.
        if connected?(socket), do: Projects.subscribe(project)

        {:ok,
         socket
         |> assign(:project, project)
         # The closure captures `project`, never `socket`.
         |> assign_async(:stats, fn -> {:ok, %{stats: Projects.stats(project)}} end)}

      {:error, :not_found} ->
        # An unknown or malformed id is an expected miss, not a crash.
        {:ok, socket |> put_flash(:error, "Project not found.") |> redirect(to: ~p"/")}
    end
  end

  # The filter lives in the URL, so it survives a reconnect and a reload.
  @impl true
  def handle_params(params, _uri, socket) do
    status = if params["status"] in @statuses, do: params["status"], else: "open"
    tasks = Projects.list_tasks(socket.assigns.project, status)

    {:noreply,
     socket
     |> assign(:status, status)
     |> assign(:form, to_form(%{"title" => ""}, as: :task))
     |> stream(:tasks, tasks, reset: true)}
  end

  @impl true
  def handle_event("validate", %{"task" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: :task))}
  end

  # Subscribers, this LiveView included, get {:task_created, task}.
  def handle_event("save", %{"task" => params}, socket) do
    %{current_user: user, project: project} = socket.assigns

    case Projects.create_task(user, project, params) do
      {:ok, _task} -> {:noreply, assign(socket, :form, to_form(%{"title" => ""}, as: :task))}
      {:error, _reason} -> {:noreply, put_flash(socket, :error, "Task was not created.")}
    end
  end

  # The context authorizes every event: an event arrives whether or not
  # its button was rendered for this user.
  def handle_event("delete_task", %{"id" => id}, socket) do
    case Projects.delete_task(socket.assigns.current_user, id) do
      {:ok, task} -> {:noreply, stream_delete(socket, :tasks, task)}
      {:error, _reason} -> {:noreply, put_flash(socket, :error, "Task was not deleted.")}
    end
  end

  @impl true
  def handle_info({:task_created, task}, socket) do
    {:noreply, stream_insert(socket, :tasks, task)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <h1>{@project.name}</h1>

    <.async_result :let={stats} assign={@stats}>
      <:loading>Loading statistics…</:loading>
      <:failed>Statistics are unavailable.</:failed>
      <p id="stats">{stats.open} open</p>
    </.async_result>

    <nav>
      <.link
        :for={status <- ~w(open done)}
        id={"filter-#{status}"}
        patch={~p"/projects/#{@project.id}?status=#{status}"}
      >
        {status}
      </.link>
    </nav>

    <%!-- id + phx-change: the client restores the input after a reconnect. --%>
    <.form for={@form} id="task-form" phx-change="validate" phx-submit="save">
      <input type="text" name={@form[:title].name} value={@form[:title].value} />
    </.form>

    <ul id="tasks" phx-update="stream">
      <li :for={{dom_id, task} <- @streams.tasks} id={dom_id}>
        {task.title}
        <%!-- phx-value-id, never phx-value-value: a button's own value wins. --%>
        <button
          :if={@project.owner_id == @current_user.id}
          phx-click="delete_task"
          phx-value-id={task.id}
        >
          Delete
        </button>
      </li>
    </ul>
    """
  end
end
