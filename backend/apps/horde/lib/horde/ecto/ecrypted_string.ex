defmodule Horde.Ecto.EncryptedBinary do
  @moduledoc """
  Encrypted binary data type for Ecto
  """

  use Cloak.Ecto.Binary, vault: Horde.Vault
end
