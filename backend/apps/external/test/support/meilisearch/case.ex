defmodule External.MeilisearchCase do
  @moduledoc """
  This module defines the setup for tests for Meilisearch
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      import External.MeilisearchCase
      import Mox

      alias External.Meilisearch.HTTPMock, as: MeilisearchHTTPMock
    end
  end
end
