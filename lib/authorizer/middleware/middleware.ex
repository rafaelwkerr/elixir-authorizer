defmodule Authorizer.Middleware do
  @moduledoc """
    Module responsible for execute the pipeline of project
  """

  alias Authorizer.JsonParse
  alias Authorizer.Dispatch

  def process(input) do
    input
    |> String.trim
    |> JsonParse.decode
    |> Dispatch.execute
    |> JsonParse.encode
  end

end