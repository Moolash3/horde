defmodule Api.Authorization.Context do
  @moduledoc """
  A wellformed struct containing Authorization Information

  This is similar to the MyApp.Scope struct found in new Phoenix projects, it
  contains the current_user, the scope of their authorization, all features and
  permissions that are currently available, and some additional request
  metadata.
  """

  alias Api.Authorization.Scope

  defstruct [
    :features,
    :permissions,
    :request,
    :scope,
    :user
  ]

  @type t() :: %__MODULE__{
          permissions: list(module()),
          request: %{
            required(:id) => String.t()
          },
          scope: Scope.t(),
          user: Horde.User.t() | nil
        }

  @doc """
  Builds an Authorization Context from a Request

  This will always include a user and request information if possible, and
  optionally the scope information if a header is set.
  """
  @spec from_conn(conn :: Plug.Conn.t(), user :: Horde.User.t() | nil) :: t()
  def from_conn(%Plug.Conn{} = conn, user) do
    scope = Scope.get(conn)
    user = user(user)

    %__MODULE__{
      features: features(scope),
      permissions: [],
      request: request(conn),
      scope: scope,
      user: user
    }
  end

  defp features(_scope) do
    []
  end

  defp request(%Plug.Conn{} = conn) do
    %{
      id: request_id(conn)
    }
  end

  defp request_id(%Plug.Conn{} = conn) do
    case Plug.Conn.get_resp_header(conn, "x-request-id") do
      [request_id] when is_binary(request_id) ->
        request_id

      _ ->
        nil
    end
  end

  defp user(%Horde.User{} = user) do
    Horde.Repo.reload(user)
  end

  defp user(nil), do: nil

  @doc """
  This is used to set the scope of the context

  In the cases where a dynamic scope is required, the scope can be reconfigured
  here to have a new set of permissions and features.
  """
  @spec set_scope(context :: t(), scope :: Scope.t()) :: t()
  def set_scope(%__MODULE__{} = context, scope) when is_struct(scope) do
    %{
      context
      | scope: scope,
        features: features(scope),
        permissions: []
    }
  end

  @doc """
  This is used to lookup and set the scope of the context

  In the cases where a dynamic scope is required, the scope can be reconfigured
  here to have a new set of permissions and features.
  """
  @spec set_scope(context :: t(), scope_type :: atom(), scope_id :: String.t()) :: t()
  def set_scope(%__MODULE__{} = context, scope_type, scope_id) do
    scope = Scope.get(scope_type, scope_id)

    %{
      context
      | scope: scope,
        features: features(scope),
        permissions: []
    }
  end

  @doc """
  This is used to lookup and set the scope of the context via another resource

  In the cases where a dynamic scope is required, the scope can be reconfigured
  here to have a new set of permissions and features.
  """
  @spec set_scope(context :: t(), scope_type :: atom(), scope_id :: String.t()) :: t()
  def set_scope(%__MODULE__{} = context, scope_type, resource_type, resource_id) do
    scope = Scope.get(scope_type, resource_type, resource_id)

    %{
      context
      | scope: scope,
        features: features(scope),
        permissions: []
    }
  end
end
