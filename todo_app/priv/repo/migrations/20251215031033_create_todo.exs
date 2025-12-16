defmodule TodoApp.Repo.Migrations.CreateTodo do
  use Ecto.Migration

  def change do
    create table(:todo) do

      timestamps(type: :utc_datetime)
    end
  end
end
