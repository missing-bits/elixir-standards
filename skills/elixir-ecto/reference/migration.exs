# Three migrations, each its own file under priv/repo/migrations/.
# Rules: ecto-uuid-keys, ecto-migration-reversible, ecto-migration-content,
# ecto-portable. Every command here runs on both SQLite and Postgres.

# 1. Schema migration: reversible, so change/0 is enough.
defmodule MyApp.Repo.Migrations.CreateOrders do
  use Ecto.Migration

  def change do
    create table(:orders, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :reference, :string, null: false
      add :note, :string
      add :total_cents, :integer, null: false
      add :status, :string, null: false, default: "open"
      add :customer_id, references(:customers, type: :binary_id, on_delete: :restrict), null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:orders, [:reference])
    # No adapter indexes a foreign key column for you.
    create index(:orders, [:customer_id])
    create constraint(:orders, :total_cents_non_negative, check: "total_cents >= 0")
  end
end

# 2. Widening a column without `modify` (SQLite has no ALTER COLUMN):
#    add the new column here, backfill in step 3, drop the old one in a
#    later migration once nothing reads it.
defmodule MyApp.Repo.Migrations.AddOrdersNoteText do
  use Ecto.Migration

  def change do
    alter table(:orders) do
      add :note_text, :text
    end
  end
end

# 3. Data migration: its own file, plain SQL, no application schemas.
defmodule MyApp.Repo.Migrations.BackfillOrdersNoteText do
  use Ecto.Migration

  def change do
    execute(
      "UPDATE orders SET note_text = note WHERE note_text IS NULL",
      "UPDATE orders SET note_text = NULL"
    )
  end
end
