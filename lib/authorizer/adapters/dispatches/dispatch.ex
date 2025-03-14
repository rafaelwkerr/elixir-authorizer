defmodule Authorizer.Dispatch do
  @moduledoc """
    Module responsible for handler and dispatch the event to the correct worker
  """

  alias Authorizer.Service
  alias Authorizer.Helpers

  def execute(%{"account" => data}) do    
    Service.Account.create(Helpers.atomize_keys(%{"account" => data}))
    Service.Account.get()
    |> Map.delete(:transactions)
  end

  def execute(%{"transaction" => data}) do
    Service.Account.checkout(Helpers.atomize_keys(%{"transaction" => data}))
    Service.Account.get()
    |> Map.delete(:transactions)
  end

  def execute(_) do
    %{violations: ["Invalid operation"]}
  end
    
end