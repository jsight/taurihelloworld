defmodule TodoApp.Todos do
  @moduledoc """
  The Todos context.
  """

  import Ecto.Query, warn: false
  alias TodoApp.Repo

  alias TodoApp.Todos.Todo

  @doc """
  Returns the list of todo.

  ## Examples

      iex> list_todo()
      [%Todo{}, ...]

  """
  def list_todo do
    Repo.all(Todo)
  end

  @doc """
  Gets a single todo.

  Raises `Ecto.NoResultsError` if the Todo does not exist.

  ## Examples

      iex> get_todo!(123)
      %Todo{}

      iex> get_todo!(456)
      ** (Ecto.NoResultsError)

  """
  def get_todo!(id), do: Repo.get!(Todo, id)

  @doc """
  Creates a todo.

  ## Examples

      iex> create_todo(%{field: value})
      {:ok, %Todo{}}

      iex> create_todo(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_todo(attrs) do
    %Todo{}
    |> Todo.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a todo.

  ## Examples

      iex> update_todo(todo, %{field: new_value})
      {:ok, %Todo{}}

      iex> update_todo(todo, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_todo(%Todo{} = todo, attrs) do
    todo
    |> Todo.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a todo.

  ## Examples

      iex> delete_todo(todo)
      {:ok, %Todo{}}

      iex> delete_todo(todo)
      {:error, %Ecto.Changeset{}}

  """
  def delete_todo(%Todo{} = todo) do
    Repo.delete(todo)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking todo changes.

  ## Examples

      iex> change_todo(todo)
      %Ecto.Changeset{data: %Todo{}}

  """
  def change_todo(%Todo{} = todo, attrs \\ %{}) do
    Todo.changeset(todo, attrs)
  end

  alias TodoApp.Todos.TodoLive

  @doc """
  Returns the list of todos.

  ## Examples

      iex> list_todos()
      [%TodoLive{}, ...]

  """
  def list_todos do
    Repo.all(TodoLive)
  end

  @doc """
  Gets a single todo_live.

  Raises `Ecto.NoResultsError` if the Todo live does not exist.

  ## Examples

      iex> get_todo_live!(123)
      %TodoLive{}

      iex> get_todo_live!(456)
      ** (Ecto.NoResultsError)

  """
  def get_todo_live!(id), do: Repo.get!(TodoLive, id)

  @doc """
  Creates a todo_live.

  ## Examples

      iex> create_todo_live(%{field: value})
      {:ok, %TodoLive{}}

      iex> create_todo_live(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_todo_live(attrs) do
    %TodoLive{}
    |> TodoLive.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a todo_live.

  ## Examples

      iex> update_todo_live(todo_live, %{field: new_value})
      {:ok, %TodoLive{}}

      iex> update_todo_live(todo_live, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_todo_live(%TodoLive{} = todo_live, attrs) do
    todo_live
    |> TodoLive.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a todo_live.

  ## Examples

      iex> delete_todo_live(todo_live)
      {:ok, %TodoLive{}}

      iex> delete_todo_live(todo_live)
      {:error, %Ecto.Changeset{}}

  """
  def delete_todo_live(%TodoLive{} = todo_live) do
    Repo.delete(todo_live)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking todo_live changes.

  ## Examples

      iex> change_todo_live(todo_live)
      %Ecto.Changeset{data: %TodoLive{}}

  """
  def change_todo_live(%TodoLive{} = todo_live, attrs \\ %{}) do
    TodoLive.changeset(todo_live, attrs)
  end

  @doc """
  Gets todos by status
  """
  def list_todos_by_status(status) do
    TodoLive
    |> where([t], t.status == ^status)
    |> Repo.all()
  end

  @doc """
  Gets pending todos (status = 'pending')
  """
  def list_pending_todos do
    list_todos_by_status("pending")
  end

  @doc """
  Gets completed todos (status = 'completed')
  """
  def list_completed_todos do
    list_todos_by_status("completed")
  end

  @doc """
  Marks todo as in progress
  """
  def mark_todo_in_progress(%TodoLive{} = todo_live) do
    todo_live
    |> TodoLive.changeset(%{status: "in_progress"})
    |> Repo.update()
  end

  @doc """
  Completes a todo (sets status to 'completed' and completed = true)
  """
  def complete_todo(%TodoLive{} = todo_live) do
    todo_live
    |> TodoLive.changeset(%{status: "completed", completed: true})
    |> Repo.update()
  end

  @doc """
  Sync completed boolean with status field
  """
  def sync_completed_with_status(%TodoLive{} = todo_live) do
    status = if todo_live.completed, do: "completed", else: "pending"

    todo_live
    |> TodoLive.changeset(%{status: status})
    |> Repo.update()
  end

  @doc """
  Gets todos by priority level
  """
  def list_todos_by_priority(priority) do
    TodoLive
    |> where([t], t.priority == ^priority)
    |> Repo.all()
  end

  @doc """
  Gets overdue todos
  """
  def list_overdue_todos do
    now = DateTime.utc_now()

    TodoLive
    |> where([t], t.due_date < ^now and t.completed == false)
    |> Repo.all()
  end

  @doc """
  Gets upcoming todos (due within next 7 days)
  """
  def list_upcoming_todos do
    week_from_now = DateTime.add(DateTime.utc_now(), 7, :day)

    TodoLive
    |> where([t], t.due_date <= ^week_from_now and t.completed == false)
    |> Repo.all()
  end
end
