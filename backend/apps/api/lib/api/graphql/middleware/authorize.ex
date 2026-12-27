defmodule Api.Graphql.Middleware.Authorize do
  @moduledoc """
  Absinthe Middleware that is used Authorize an operation
  """

  @behaviour Absinthe.Middleware

  @impl Absinthe.Middleware
  def call(
        %Absinthe.Resolution{
          context: %{
            authorization_context: %Api.Authorization.Context{
              scope: scope,
              user: %Horde.User{id: user_id}
            }
          }
        } = resolution,
        UserOwned
      ) do
    case user_id == Util.Map.get(scope, :user_id, nil) do
      true ->
        resolution

      false ->
        Absinthe.Resolution.put_result(resolution, {:error, 403})
    end
  end
end
