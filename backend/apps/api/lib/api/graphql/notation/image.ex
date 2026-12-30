defmodule Api.Graphql.Notation.Image do
  @moduledoc """
  Resolves the image (defined by key) for an object
  """

  defmacro image(key) do
    quote do
      field(unquote(key), :image,
        do:
          resolve(fn parent, _args, resolution ->
            Api.Graphql.Notation.Image.image(parent, unquote(key), resolution)
          end)
      )
    end
  end

  @type image() :: {:ok, %{alt: String.t(), src: String.t(), height: integer(), width: integer()}}

  @doc """
  Absinthe Resolver for an image
  """
  @spec image(parent :: struct(), key :: atom(), resolution :: Absinthe.Resolution.t()) :: image()
  def image(%_struct{} = _parent, _key, %Absinthe.Resolution{}) do
    %{}
    |> Map.put(:alt, "alt")
    |> Map.put(:src, "src")
    |> Map.put(:height, 100)
    |> Map.put(:width, 100)
    |> then(&{:ok, &1})
  end
end
