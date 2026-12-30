defmodule External.Meilisearch.Adapter do
  @moduledoc false

  @type headers() :: Finch.Request.headers()
  @type response() :: {:ok, Finch.Response.t()} | {:error, Mint.Types.error()}

  @callback post(Finch.Request.url(), Finch.Request.body(), headers()) :: response()
  @callback patch(Finch.Request.url(), Finch.Request.body(), headers()) :: response()
  @callback put(Finch.Request.url(), Finch.Request.body(), headers()) :: response()
  @callback get(Finch.Request.url(), headers()) :: response()
  @callback delete(Finch.Request.url(), headers()) :: response()
end
