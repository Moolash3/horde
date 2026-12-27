defmodule Api.Authorization.Scope do
  @moduledoc """
  Functions for dealing with Authorization Scope

  Authorization Scope can be provided as an http header, or through other means
  like Absinthe middleware and defines what permissions will be loaded into the
  Authorization Context.

  ## Scope Limitations

  There are a few cavaets to using the scope:

  1. All deleted/disbanded/otherwise-hidden scopes are not queryable by design,
  as these deleted resources do not have any permissions or features that a
  user should be able to see.
  """

  require Ecto.Query

  @type t() :: Horde.User.t() | nil

  @scopes [
    Horde.User,
    nil
  ]

  @doc """
  Gets the Authorization Scope for a given Request

  ## Example

  Given an http header of:

  ```
  X-Horde-Scope: user=ca4b39c5-dcef-4997-ad6c-5cc041d76c72
  ```

  The scope would be the Horde.Team with an id of
  "ca4b39c5-dcef-4997-ad6c-5cc041d76c72".
  """
  @spec get(conn :: Plug.Conn.t()) :: t()
  def get(%Plug.Conn{} = conn) do
    with {:ok, scope_header} <- extract_scope_header(conn),
         {:ok, {type, id}} <- parse_scope_header(scope_header),
         do: get(type, id)
  end

  @doc """
  Gets the Authorization Scope for a given type and id

  ## Example

  Given an type of `:user` and an id of
  `"ca4b39c5-dcef-4997-ad6c-5cc041d76c72"`:

  The scope would be the Horde.User with an id of
  "ca4b39c5-dcef-4997-ad6c-5cc041d76c72".
  """
  @spec get(type :: list(atom()), id :: String.t()) :: t()
  def get(types, id) when is_list(types) do
    types
    |> Enum.map(&get(&1, id))
    |> Enum.find(&(not is_nil(&1)))
  end

  @spec get(type :: atom() | String.t(), id :: String.t()) :: t()
  def get(type, id) do
    with {:ok, type} <- validate_type(type),
         {:ok, id} <- validate_id(id) do
      load_scope(type, id)
    end
  end

  @doc """
  Gets the Authorization Scope for a given type and id

  ## Example

  Given an type of `:user` and a resource_type of Horde.BookReview, and an id of
  `"ca4b39c5-dcef-4997-ad6c-5cc041d76c72"`:

  The scope would be the user association of the Horde.BookReview that has an
  id of "ca4b39c5-dcef-4997-ad6c-5cc041d76c72".
  """
  @spec get(type :: atom() | String.t(), resource_type :: atom(), id :: String.t()) :: t()
  def get(type, resource_type, id) do
    with {:ok, type} <- validate_type(type),
         {:ok, id} <- validate_id(id) do
      load_scope(type, resource_type, id)
    end
  end

  defp extract_scope_header(%Plug.Conn{} = conn) do
    case Plug.Conn.get_req_header(conn, "x-horde-scope") do
      [header] when is_binary(header) ->
        {:ok, header}

      _ ->
        nil
    end
  end

  defp parse_scope_header(scope_header) when is_binary(scope_header) do
    case String.split(scope_header, "=") do
      [type, id] ->
        {:ok, {type, id}}

      _ ->
        nil
    end
  end

  defp validate_type(type) when is_atom(type) do
    validate_type(Atom.to_string(type))
  end

  defp validate_type(type) when is_binary(type) do
    case type do
      "user" -> {:ok, Horde.User}
      _ -> nil
    end
  end

  defp validate_id(id) when is_binary(id) do
    case Ecto.UUID.cast(id) do
      {:ok, uuid} -> {:ok, uuid}
      :error -> nil
    end
  end

  defp load_scope(scope, resource, id)
       when scope == Horde.User and is_atom(resource) and is_binary(id) do
    resource
    |> Ecto.Query.from()
    |> Ecto.Query.join(:inner, [r], s in assoc(r, :user), as: :scope)
    |> Ecto.Query.select([scope: s], s)
    |> Ecto.Query.where([r], r.id == ^id)
    |> Horde.Repo.one()
  end

  defp load_scope(scope, id) when is_atom(scope) and is_binary(id) do
    scope
    |> Ecto.Query.from(as: :scope)
    |> Ecto.Query.where([s], s.id == ^id)
    |> Horde.Repo.one()
  end

  def set(%Plug.Conn{} = conn, %struct{} = scope) when struct in @scopes do
    Plug.Conn.put_req_header(conn, "x-horde-scope", encode(scope))
  end

  defp encode(%Horde.User{id: id}) do
    "user=#{id}"
  end
end
