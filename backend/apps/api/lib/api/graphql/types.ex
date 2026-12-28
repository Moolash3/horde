defmodule Api.Graphql.Types do
  @moduledoc """
  API Types
  """

  use Api, :types

  object :image do
    field(:alt, :string)
    field(:src, :string)
    field(:height, :integer)
    field(:width, :integer)
  end
end
