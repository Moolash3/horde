defmodule External.Error do
  @moduledoc """
  Logs and returns errors from external apis
  """

  require Logger

  @type t() :: %__MODULE__{message: String.t(), metadata: map()}
  defexception [:message, :metadata]

  @spec log_and_return(
          response :: External.Response.response() | map() | String.t(),
          api :: String.t()
        ) ::
          External.Response.response()
  def log_and_return({:error, %Mint.TransportError{reason: reason} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{reason: reason}
    }

    Logger.error("#{error.message} #{inspect(reason)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, response}
  end

  def log_and_return({:error, %Req.TransportError{reason: reason} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{reason: reason}
    }

    Logger.error("#{error.message} #{inspect(reason)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, response}
  end

  def log_and_return({:error, %Finch.TransportError{reason: reason} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{reason: reason}
    }

    Logger.error("#{error.message} #{inspect(reason)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, response}
  end

  def log_and_return({:error, %_{} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{response_body: response.body}
    }

    Logger.error("#{error.message} #{inspect(error.metadata.response_body)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, Util.Map.get(response, :body, %{})}
  end

  def log_and_return({:error, %{} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{response_body: response.body}
    }

    Logger.error("#{error.message} #{inspect(error.metadata.response_body)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, Util.Map.get(response, :body, %{})}
  end

  def log_and_return({:error, response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} failed",
      metadata: %{}
    }

    Logger.error("#{error.message} #{inspect(response)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, response}
  end

  def log_and_return({:ok, %Mint.TransportError{reason: reason} = response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} returned failure status code",
      metadata: %{reason: reason}
    }

    Logger.error("#{error.message} #{inspect(reason)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, response}
  end

  def log_and_return({:ok, response}, api) do
    error = %__MODULE__{
      message: "Request to #{api} returned failure status code",
      metadata: %{response_body: response.body}
    }

    Logger.error("#{error.message} #{inspect(error.metadata.response_body)}",
      trace: true,
      log_group: api
    )

    report_error(error)
    {:error, Util.Map.get(response, :body, %{})}
  end

  defp report_error(error) do
    raise error
  end
end
