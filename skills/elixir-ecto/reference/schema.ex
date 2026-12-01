# One schema with two use-case changesets. Rules: ecto-money,
# ecto-uuid-keys, ecto-timestamps-utc, ecto-cast-allow-list, ecto-constraints.
defmodule MyApp.Sales.Order do
  use Ecto.Schema
  import Ecto.Changeset

  # Usually in a shared base module (`use MyApp.Schema`). For UUIDv7 use
  # {:id, Ecto.UUID, autogenerate: [version: 7]}; :binary_id rejects it.
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  @timestamps_opts [type: :utc_datetime]

  schema "orders" do
    field :reference, :string
    field :note, :string
    # Integer minor units: exact on every adapter, unlike :float or :decimal on SQLite.
    field :total_cents, :integer
    field :status, Ecto.Enum, values: [:open, :paid, :cancelled], default: :open
    belongs_to :customer, MyApp.Sales.Customer
    timestamps()
  end

  # Customer-facing: only what the customer may type. customer_id, status and
  # total_cents are server-owned and never cast from these params.
  def create_changeset(order, attrs, customer, total_cents) do
    order
    |> cast(attrs, [:reference, :note])
    |> validate_required([:reference])
    |> validate_length(:note, max: 500)
    |> put_assoc(:customer, customer)
    |> put_change(:total_cents, total_cents)
    |> unique_constraint(:reference)
    |> check_constraint(:total_cents, name: :total_cents_non_negative)
  end

  # Back-office: a different use case, so a different allow-list.
  def status_changeset(order, attrs) do
    order
    |> cast(attrs, [:status])
    |> validate_required([:status])
  end
end
