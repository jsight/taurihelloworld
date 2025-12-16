defmodule TodoApp.Todo do
  use Ecto.Schema
  import Ecto.Changeset

  schema "todos" do
    field :title, :string
    field :description, :string
    field :completed, :boolean, default: false
    field :priority, :integer
    field :due_date, :utc_datetime
    field :position, :integer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(todo, attrs) do
    todo
    |> cast(attrs, [:title, :description, :completed, :priority, :due_date, :position])
    |> validate_required([:title, :description, :completed, :priority, :due_date, :position])
  end
end
