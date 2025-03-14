defmodule Authorizer.Domain.Transaction do
  @moduledoc """
    Module responsible for execute the
    business logic of an transaction
  """
  
  alias Authorizer.Domain.Transaction.Rules

  def authorize(current_account_state, transaction_operation) do

    with  {:ok, _} <- Rules.validate_account_not_initialized(current_account_state),
          {:ok, _} <- Rules.validate_card_actived(current_account_state),
          {:ok, _} <- Rules.validate_account_insufficient_limit(current_account_state, transaction_operation),
          {:ok, _} <- Rules.validate_high_frequency_small_interval(current_account_state, transaction_operation),
          {:ok, _} <- Rules.validate_doubled_transaction(current_account_state, transaction_operation)
          
    do
      current_available_limit = current_account_state[:account][:"available-limit"]
      transaction_amount = transaction_operation[:transaction][:amount]
      
      new_account = Map.put(current_account_state, 
      :account, %{"active-card": true, "available-limit": current_available_limit - transaction_amount})
      |>Map.put(:violations, [])

      Map.put(
        new_account, 
        :transactions, 
        current_account_state[:transactions] ++ [transaction_operation]
      )
    
    else
      {:error, msg} -> Map.put(current_account_state, :violations, [msg])
    end

  end  

end