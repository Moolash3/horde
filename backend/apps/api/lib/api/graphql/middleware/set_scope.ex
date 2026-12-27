defmodule Api.Graphql.Middleware.SetScope do
  @moduledoc """
  Absinthe Middleware that is used to set Authorization Scope

  ## Examples

  ### Using an ID field in the arguments

  By passing a keyword list with the type and id options. This middleware will
  set the scope to that type and id

  ```
  arg(:id, non_null(:id))
  middleware(SetScope, type: :user, id: :id)

  # %Horde.User{id: id}
  ```

  ```
  arg(:book_id, non_null(:id))
  middleware(SetScope, type: :book, id: :book_id)

  # %Horde.Book{id: book_id}
  ```

  ```
  middleware(SetScope)

  # %parent_struct{}
  ```
  """

  @behaviour Absinthe.Middleware

  @impl Absinthe.Middleware
  def call(%Absinthe.Resolution{} = resolution, config) when is_list(config) do
    call(resolution, Map.new(config))
  end

  def call(
        %Absinthe.Resolution{
          arguments: arguments,
          context: %{authorization_context: %Api.Authorization.Context{} = authorization_context}
        } = resolution,
        %{type: scope_type, id: id_field, resource: resource_type}
      )
      when is_map(arguments) do
    Kernel.put_in(
      resolution,
      [Access.key!(:context), :authorization_context],
      Api.Authorization.Context.set_scope(
        authorization_context,
        scope_type,
        resource_type,
        Map.get(arguments, id_field)
      )
    )
  end

  def call(
        %Absinthe.Resolution{
          arguments: arguments,
          context: %{authorization_context: %Api.Authorization.Context{} = authorization_context}
        } = resolution,
        %{type: scope_type, id: id_field}
      )
      when is_map(arguments) do
    Kernel.put_in(
      resolution,
      [Access.key!(:context), :authorization_context],
      Api.Authorization.Context.set_scope(
        authorization_context,
        scope_type,
        Map.get(arguments, id_field)
      )
    )
  end

  def call(
        %Absinthe.Resolution{
          source: scope,
          context: %{authorization_context: %Api.Authorization.Context{} = authorization_context}
        } = resolution,
        %{}
      )
      when not is_nil(scope) do
    Kernel.put_in(
      resolution,
      [Access.key!(:context), :authorization_context],
      Api.Authorization.Context.set_scope(
        authorization_context,
        scope
      )
    )
  end
end
