# lib/my_app_web/live/project_live.ex -> test/my_app_web/live/project_live_test.exs
#
# Assumed code: log_in/2 puts the user's token into the test session;
# MyApp.Factory builds records, as in elixir-testing.
defmodule MyAppWeb.ProjectLiveTest do
  # async: true is for Postgres; on SQLite drop it (rule ecto-sandbox).
  use MyAppWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import MyApp.Factory

  setup do
    owner = insert(:user)
    project = insert(:project, owner: owner)
    task = insert(:task, project: project, title: "Write the report")
    %{owner: owner, project: project, task: task}
  end

  describe "mount" do
    test "redirects an anonymous visitor to log in", %{conn: conn, project: project} do
      assert {:error, {:redirect, %{to: "/login"}}} = live(conn, ~p"/projects/#{project.id}")
    end

    test "redirects home for a malformed id", %{conn: conn, owner: owner} do
      assert {:error, {:redirect, %{to: "/"}}} =
               conn |> log_in(owner) |> live(~p"/projects/not-an-id")
    end
  end

  describe "delete_task" do
    # Through the rendered button: fails when the button, its event name
    # or its phx-value-* attributes drift from the handler.
    test "the owner deletes a task", %{conn: conn, owner: owner, project: project, task: task} do
      {:ok, view, _html} = conn |> log_in(owner) |> live(~p"/projects/#{project.id}")

      view |> element("#tasks-#{task.id} button", "Delete") |> render_click()

      refute has_element?(view, "#tasks-#{task.id}")
    end

    # Bypassing the element lookup plays a client that sends an event the
    # page never offered. Used for authorization tests only.
    test "is refused for a member who is not the owner", %{
      conn: conn,
      project: project,
      task: task
    } do
      member = insert(:user, member_of: project)
      {:ok, view, _html} = conn |> log_in(member) |> live(~p"/projects/#{project.id}")

      refute has_element?(view, "#tasks-#{task.id} button")
      render_click(view, "delete_task", %{"id" => task.id})

      assert has_element?(view, "#tasks-#{task.id}")
    end
  end

  describe "status filter" do
    test "is kept in the URL", %{conn: conn, owner: owner, project: project, task: task} do
      {:ok, view, _html} = conn |> log_in(owner) |> live(~p"/projects/#{project.id}")

      view |> element("#filter-done") |> render_click()

      assert_patch(view, ~p"/projects/#{project.id}?status=done")
      refute has_element?(view, "#tasks-#{task.id}")
    end
  end
end
