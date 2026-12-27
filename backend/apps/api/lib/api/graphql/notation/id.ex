defmodule Api.Graphql.Notation.Id do
  @moduledoc """
  Resolves the public id instead of an id for any object.

  Difference between this and PublicApi.Notation.PublicId is
  that is id can be null.
  """

  defmacro id() do
    quote do
      field(:id, non_null(:id), do: resolve(&Api.Graphql.Notation.Id.id/3))
    end
  end

  @doc """
  Absinthe Resolver for an ID
  """
  @spec id(parent :: struct(), args :: map(), resolution :: Absinthe.Resolution.t()) ::
          {:ok, String.t()}
  def id(%_struct{id: id}, _args, %Absinthe.Resolution{})
      when is_binary(id) and byte_size(id) > 0 do
    {:ok, id}
  end
end
