defmodule Authorizer.Domain.Account do
  @moduledoc """
    Module responsible for execute the
    business logic of an account
  """
  
  alias Authorizer.Domain.Account.Rules

  def create(current_state, new_state) do
    case Rules.validate_account_initialized(current_state) do
      {:ok, _data} -> Map.put(new_state, :violations, []) |> Map.put(:transactions, [])
      {:error, msg} -> Map.put(current_state, :violations, [msg])  
    end
  end  

end
