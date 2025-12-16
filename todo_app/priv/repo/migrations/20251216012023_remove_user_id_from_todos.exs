defmodule TodoApp.Repo.Migrations.RemoveUserIdFromTodos do
  use Ecto.Migration

  def change do
    drop_if_exists index(:todos, [:user_id])

    alter table(:todos) do
      remove :user_id
    end
  end
end
