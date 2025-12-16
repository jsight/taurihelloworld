defmodule TodoApp.TodosFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `TodoApp.Todos` context.
  """

  def user_fixture(attrs \\ %{}) do
    email = Map.get(attrs, :email, "test#{System.unique_integer([:positive])}@example.com")

    {:ok, user} =
      attrs
      |> Enum.into(%{
        email: email,
        name: "Test User",
        password: "ValidPassword123!"
      })
      |> TodoApp.Accounts.register_user()

    user
  end

  @doc """
  Generate a todo_live.
  """
  def todo_live_fixture(attrs \\ %{}) do
    user = user_fixture()

    {:ok, todo_live} =
      attrs
      |> Enum.into(%{
        completed: true,
        description: "some description",
        due_date: ~U[2025-12-14 03:11:00Z],
        position: 42,
        priority: 2,
        title: "some title",
        user_id: user.id
      })
      |> TodoApp.Todos.create_todo_live()

    todo_live
  end
end
