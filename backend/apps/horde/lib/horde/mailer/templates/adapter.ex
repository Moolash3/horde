defmodule Horde.Mailer.Templates.Adapter do
  @moduledoc """
  Adapter Behaviour for Templating
  """

  @callback apply(email :: Swoosh.Email.t()) :: Swoosh.Email.t()
end
