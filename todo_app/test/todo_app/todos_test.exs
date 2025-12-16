defmodule TodoApp.TodosTest do
  use TodoApp.DataCase

  alias TodoApp.Todos

  describe "todos" do
    alias TodoApp.Todos.TodoLive

    import TodoApp.TodosFixtures

    @invalid_attrs %{
      position: nil,
      priority: nil,
      description: nil,
      title: nil,
      completed: nil,
      due_date: nil
    }

    test "list_todos/0 returns all todos" do
      todo_live = todo_live_fixture()
      assert Todos.list_todos() == [todo_live]
    end

    test "get_todo_live!/1 returns the todo_live with given id" do
      todo_live = todo_live_fixture()
      assert Todos.get_todo_live!(todo_live.id) == todo_live
    end

    test "create_todo_live/1 with valid data creates a todo_live" do
      user = user_fixture()

      valid_attrs = %{
        position: 42,
        priority: 2,
        description: "some description",
        title: "some title",
        completed: true,
        due_date: ~U[2025-12-14 03:11:00Z],
        user_id: user.id
      }

      assert {:ok, %TodoLive{} = todo_live} = Todos.create_todo_live(valid_attrs)
      assert todo_live.position == 42
      assert todo_live.priority == 2
      assert todo_live.description == "some description"
      assert todo_live.title == "some title"
      assert todo_live.completed == true
      assert todo_live.due_date == ~U[2025-12-14 03:11:00Z]
      assert todo_live.user_id == user.id
    end

    test "create_todo_live/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Todos.create_todo_live(@invalid_attrs)
    end

    test "update_todo_live/2 with valid data updates the todo_live" do
      todo_live = todo_live_fixture()

      update_attrs = %{
        position: 43,
        priority: 43,
        description: "some updated description",
        title: "some updated title",
        completed: false,
        due_date: ~U[2025-12-15 03:11:00Z]
      }

      assert {:ok, %TodoLive{} = todo_live} = Todos.update_todo_live(todo_live, update_attrs)
      assert todo_live.position == 43
      assert todo_live.priority == 43
      assert todo_live.description == "some updated description"
      assert todo_live.title == "some updated title"
      assert todo_live.completed == false
      assert todo_live.due_date == ~U[2025-12-15 03:11:00Z]
    end

    test "update_todo_live/2 with invalid data returns error changeset" do
      todo_live = todo_live_fixture()
      assert {:error, %Ecto.Changeset{}} = Todos.update_todo_live(todo_live, @invalid_attrs)
      assert todo_live == Todos.get_todo_live!(todo_live.id)
    end

    test "delete_todo_live/1 deletes the todo_live" do
      todo_live = todo_live_fixture()
      assert {:ok, %TodoLive{}} = Todos.delete_todo_live(todo_live)
      assert_raise Ecto.NoResultsError, fn -> Todos.get_todo_live!(todo_live.id) end
    end

    test "change_todo_live/1 returns a todo_live changeset" do
      todo_live = todo_live_fixture()
      assert %Ecto.Changeset{} = Todos.change_todo_live(todo_live)
    end
  end
end
