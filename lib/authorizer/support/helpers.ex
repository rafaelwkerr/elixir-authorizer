defmodule Authorizer.Helpers do
  @moduledoc """
  Functions to transform maps
  """

  def atomize_keys(map = %{}) do
    map
    |> Enum.map(fn {k, v} -> {String.to_atom(k), atomize_keys(v)} end)
    |> Enum.into(%{})
  end

  def atomize_keys(not_a_map) do
    not_a_map
  end

end
