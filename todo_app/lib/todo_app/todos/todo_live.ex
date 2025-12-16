defmodule TodoApp.Todos.TodoLive do
  use Ecto.Schema
  import Ecto.Changeset

  schema "todos" do
    field(:title, :string)
    field(:description, :string)
    field(:completed, :boolean, default: false)
    field(:priority, :integer, default: 1)
    field(:due_date, :utc_datetime)
    field(:position, :integer, default: 0)

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(todo_live, attrs) do
    todo_live
    |> cast(attrs, [:title, :description, :completed, :priority, :due_date, :position])
    |> validate_required([:title, :description])
    |> validate_inclusion(:priority, 1..5)
    |> validate_length(:title, min: 1, max: 255)
    |> validate_length(:description, max: 1000)
  end
end
