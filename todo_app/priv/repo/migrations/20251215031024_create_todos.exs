defmodule TodoApp.Repo.Migrations.CreateTodos do
  use Ecto.Migration

  def change do
    create table(:todos) do
      add :title, :string
      add :description, :text
      add :completed, :boolean, default: false, null: false
      add :priority, :integer
      add :due_date, :utc_datetime
      add :position, :integer

      timestamps(type: :utc_datetime)
    end
  end
end
