defmodule Api do
  @moduledoc """
  The entrypoint for defining your graphql interface, such
  as types and resolvers

  This can be used in your application as:

      use Api, :types

  The definitions below will be executed for every types,
  resolvers, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def types do
    quote do
      use Absinthe.Schema.Notation
      use Absinthe.Relay.Schema.Notation, :modern

      alias Api.Graphql.Absinthe.Dataloader
      alias Api.Graphql.Middleware.Authorize
      alias Api.Graphql.Middleware.SetScope

      import Api.Graphql.Notation.Id, only: [id: 0]
      import Api.Graphql.Notation.Image, only: [image: 1]
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
