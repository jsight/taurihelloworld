defmodule TodoAppWeb.TodoLiveLiveTest do
  use TodoAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import TodoApp.TodosFixtures

  defp create_todo_live(_) do
    user = user_fixture()
    todo_live = todo_live_fixture(%{user_id: user.id})

    %{todo_live: todo_live, user: user}
  end

  @create_attrs %{
    position: 42,
    priority: 2,
    description: "some description",
    title: "some title",
    completed: true,
    due_date: "2025-12-14T03:11:00Z"
  }
  @update_attrs %{
    position: 43,
    priority: 3,
    description: "some updated description",
    title: "some updated title",
    completed: false,
    due_date: "2025-12-15T03:11:00Z"
  }
  @invalid_attrs %{
    position: nil,
    priority: nil,
    description: nil,
    title: nil,
    completed: false,
    due_date: nil
  }
  defp create_todo_live(_) do
    todo_live = todo_live_fixture()

    %{todo_live: todo_live}
  end

  describe "Index" do
    setup [:create_todo_live]

    test "lists all todos", %{conn: conn, todo_live: todo_live} do
      {:ok, _index_live, html} = live(conn, ~p"/todos")

      assert html =~ "Listing Todos"
      assert html =~ todo_live.title
    end

    test "saves new todo_live", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/todos")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Todo live")
               |> render_click()
               |> follow_redirect(conn, ~p"/todos/new")

      assert render(form_live) =~ "New Todo live"

      assert form_live
             |> form("#todo_live-form", todo_live: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#todo_live-form", todo_live: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/todos")

      html = render(index_live)
      assert html =~ "Todo live created successfully"
      assert html =~ "some title"
    end

    test "updates todo_live in listing", %{conn: conn, todo_live: todo_live} do
      {:ok, index_live, _html} = live(conn, ~p"/todos")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#todos-#{todo_live.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/todos/#{todo_live}/edit")

      assert render(form_live) =~ "Edit Todo live"

      assert form_live
             |> form("#todo_live-form", todo_live: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#todo_live-form", todo_live: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/todos")

      html = render(index_live)
      assert html =~ "Todo live updated successfully"
      assert html =~ "some updated title"
    end

    test "deletes todo_live in listing", %{conn: conn, todo_live: todo_live} do
      {:ok, index_live, _html} = live(conn, ~p"/todos")

      assert index_live |> element("#todos-#{todo_live.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#todos-#{todo_live.id}")
    end
  end

  describe "Show" do
    setup [:create_todo_live]

    test "displays todo_live", %{conn: conn, todo_live: todo_live} do
      {:ok, _show_live, html} = live(conn, ~p"/todos/#{todo_live}")

      assert html =~ "Show Todo live"
      assert html =~ todo_live.title
    end

    test "updates todo_live and returns to show", %{conn: conn, todo_live: todo_live} do
      {:ok, show_live, _html} = live(conn, ~p"/todos/#{todo_live}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/todos/#{todo_live}/edit?return_to=show")

      assert render(form_live) =~ "Edit Todo live"

      assert form_live
             |> form("#todo_live-form", todo_live: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#todo_live-form", todo_live: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/todos/#{todo_live}")

      html = render(show_live)
      assert html =~ "Todo live updated successfully"
      assert html =~ "some updated title"
    end
  end
end
