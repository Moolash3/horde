defmodule Horde.Repo do
  @moduledoc false

  use Ecto.Repo,
    otp_app: :horde,
    adapter: Ecto.Adapters.Postgres
end
