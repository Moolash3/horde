defmodule Horde.Mailer.Email.Registration do
  @moduledoc """
  Emails when registering a new account.
  """

  @spec send(email :: String.t(), url :: String.t()) :: Horde.Mailer.response()
  def send(email, url) do
    Swoosh.Email.new()
    |> Swoosh.Email.from({"Horde", "noreply@hord.ing"})
    |> Swoosh.Email.to(email)
    |> Swoosh.Email.put_provider_option(
      :substitution_data,
      %{url: url}
    )
    |> Horde.Mailer.deliver()
  end
end
