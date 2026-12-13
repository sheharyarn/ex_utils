defmodule ExUtils.Tests.Ecto.Changesets do
  use ExUnit.Case, async: true
  import ExUtils.Ecto.Changesets

  defmodule Profile do
    @moduledoc false
    use Ecto.Schema
    import Ecto.Changeset

    embedded_schema do
      field :platform, :string
      field :username, :string
    end

    def changeset(profile, attrs), do: cast(profile, attrs, [:platform, :username])
  end

  defmodule User do
    @moduledoc false
    use Ecto.Schema
    import Ecto.Changeset

    schema "users" do
      field :name, :string
      field :email, :string
      embeds_many :profiles, Profile

      embeds_one :settings, Settings, on_replace: :update do
        field :theme, :string
        field :alerts_enabled?, :boolean
      end
    end

    def changeset(user, attrs) do
      user
      |> cast(attrs, [:name, :email])
      |> cast_embed(:profiles, with: &Profile.changeset/2)
      |> cast_embed(:settings, with: &cast(&1, &2, [:theme, :alerts_enabled?]))
    end
  end

  describe "put_new_change/3" do
    test "puts a value when the field is nil" do
      changeset = Ecto.Changeset.change(%User{name: nil})

      assert changeset = put_new_change(changeset, :name, "Ada")
      assert changeset.changes == %{name: "Ada"}
    end

    test "accepts a function for lazy execution" do
      changeset = Ecto.Changeset.change(%User{name: nil})

      assert changeset = put_new_change(changeset, :name, fn -> "Ada" end)
      assert changeset.changes == %{name: "Ada"}
    end

    test "preserves an existing field value" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"})

      assert changeset = put_new_change(changeset, :name, "Grace")
      assert changeset.changes == %{}
    end

    test "preserves an existing change" do
      changeset = Ecto.Changeset.change(%User{name: nil}, %{name: "Ada"})

      assert changeset = put_new_change(changeset, :name, "Grace")
      assert changeset.changes == %{name: "Ada"}
    end
  end

  describe "prevent_change/3" do
    test "adds an error when changing an existing value" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"}, %{name: "Grace"})
      changeset = prevent_change(changeset, :name)

      refute changeset.valid?
      assert changeset.errors == [name: {"cannot modify", []}]
    end

    test "allows changing an ignored initial value" do
      changeset = Ecto.Changeset.change(%User{name: nil}, %{name: "Ada"})
      changeset = prevent_change(changeset, :name)

      assert changeset.valid?
      assert changeset.errors == []
    end

    test "accepts custom ignored initial values" do
      changeset = Ecto.Changeset.change(%User{name: ""}, %{name: "Ada"})
      changeset = prevent_change(changeset, :name, ignore: [nil, ""])

      assert changeset.valid?
      assert changeset.errors == []
    end

    test "uses a custom error message" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"}, %{name: "Grace"})
      changeset = prevent_change(changeset, :name, message: "is permanent")

      assert changeset.errors == [name: {"is permanent", []}]
    end

    test "allows an unchanged value" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"})
      changeset = Ecto.Changeset.force_change(changeset, :name, "Ada")
      changeset = prevent_change(changeset, :name)

      assert changeset.valid?
      assert changeset.errors == []
    end
  end

  describe "validate_email/3" do
    test "trims and lowercases the address before validating it" do
      changeset = User.changeset(%User{}, %{email: "  Ada+Notes@Example.COM  "})
      changeset = validate_email(changeset, :email)

      assert changeset.valid?
      assert changeset.changes.email == "ada+notes@example.com"
    end

    test "adds an error for an address without a second-level domain" do
      changeset = User.changeset(%User{}, %{email: "ada@localhost"})
      changeset = validate_email(changeset, :email)

      refute changeset.valid?
      assert changeset.errors == [email: {"is not a valid email address", []}]
    end

    test "uses a custom error message on the given field" do
      changeset = Profile.changeset(%Profile{}, %{username: "ada"})
      changeset = validate_email(changeset, :username, message: "must be an email")

      assert changeset.errors == [username: {"must be an email", []}]
    end

    test "skips unchanged values" do
      changeset = User.changeset(%User{email: "Invalid"}, %{})
      assert validate_email(changeset, :email) == changeset
    end

    test "allows clearing an existing address" do
      changeset = User.changeset(%User{email: "ada@example.com"}, %{email: nil})
      changeset = validate_email(changeset, :email)

      assert changeset.valid?
      assert changeset.changes.email == nil
    end
  end

  describe "changes_diff/1" do
    test "returns previous values and new changes" do
      changeset = User.changeset(%User{name: "Ada"}, %{name: "Grace", email: "g@example.com"})

      assert {previous, changes} = changes_diff(changeset)
      assert previous == %{email: nil, name: "Ada"}
      assert changes == %{email: "g@example.com", name: "Grace"}
    end

    test "returns previous values and new changes for an embeds_one field" do
      user = %User{
        settings: %User.Settings{theme: "light", alerts_enabled?: false}
      }

      attrs = %{settings: %{theme: "dark", alerts_enabled?: true}}
      changeset = User.changeset(user, attrs)

      assert {previous, changes} = changes_diff(changeset)

      assert previous == %{settings: %{alerts_enabled?: false, theme: "light"}}

      assert changes == %{settings: %{alerts_enabled?: true, theme: "dark"}}
    end
  end

  describe "has_source?/1" do
    test "returns true for a source-backed schema" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"})

      assert has_source?(changeset)
    end

    test "returns false for an embedded schema" do
      changeset = Ecto.Changeset.change(%Profile{platform: "github"})

      refute has_source?(changeset)
    end

    test "returns false for a schemaless changeset" do
      changeset = Ecto.Changeset.change({%{name: "Ada"}, %{name: :string}})

      refute has_source?(changeset)
    end
  end

  describe "embedded_schema?/1" do
    test "returns false for a source-backed schema" do
      changeset = Ecto.Changeset.change(%User{name: "Ada"})

      refute embedded_schema?(changeset)
    end

    test "returns true for an embedded schema" do
      changeset = Ecto.Changeset.change(%Profile{platform: "github"})

      assert embedded_schema?(changeset)
    end

    test "returns false for a schemaless changeset" do
      changeset = Ecto.Changeset.change({%{name: "Ada"}, %{name: :string}})

      refute embedded_schema?(changeset)
    end
  end
end
