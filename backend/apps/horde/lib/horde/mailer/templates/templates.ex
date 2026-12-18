defmodule Horde.Mailer.Templates do
  @moduledoc """
  Applies Email Templates
  """

  @behaviour Horde.Mailer.Templates.Adapter

  @impl Horde.Mailer.Templates.Adapter
  def apply(%Swoosh.Email{} = email) do
    adapter().apply(email)
  end

  defp adapter() do
    Horde.Mailer.Templates.Default
  end
end
