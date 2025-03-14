defmodule Authorizer.Domain.Account.Rules do
  @moduledoc """
    Module responsible for validating 
    the policies of an account
  """

  @account_already_initialized "account-already-initialized"

  def validate_account_initialized(current_account_state) do
      is_initialized =  Map.has_key?(current_account_state[:account], :"active-card")

      case is_initialized do
          false -> 
              {:ok, current_account_state}
          true  ->
              {:error, @account_already_initialized}
      end
  end
end