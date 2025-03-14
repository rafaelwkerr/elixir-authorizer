defmodule Authorizer do
  @moduledoc """
  Handle the command line parsing and the dispatch to
  the various functions that end up generating a output
  """

  alias Authorizer.Middleware

  @cli_read_msg "-> insert the operation here:"

  def read_lines do
    IO.puts @cli_read_msg
    IO.read(:stdio, :line)
    |> Middleware.process
    |> IO.write

    IO.puts "\n"
    read_lines()
  end

  def main(_args) do
    read_lines()
  end

end
