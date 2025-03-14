defmodule Authorizer.Domain.Transaction.Rules do
    @moduledoc """
      Module responsible for validating 
      the policies of a transaction
    """
    
    @card_not_active "card-not-active"
    @account_not_initialized "account-not-initialized"
    @insufficient_limit "insufficient-limit"
    @high_frequency_small_interval "high-frequency-small-interval"
    @doubled_transaction "doubled-transaction"
    

    def validate_card_actived(current_account_state) do
      if Map.has_key?(current_account_state[:account], :"active-card") do
        card_value = current_account_state[:account][:"active-card"]
        case card_value do
          true  -> {:ok, current_account_state}
          false -> {:error, @card_not_active} 
        end
      else
        {:ok, current_account_state}
      end
    end

    def validate_account_not_initialized(current_account_state) do
      is_initialized =  Map.has_key?(current_account_state[:account], :"active-card")
      case is_initialized do
        false -> {:error, @account_not_initialized}
        true  -> {:ok, current_account_state} 
      end
    end

    def validate_account_insufficient_limit(current_account_state, transaction_operation) do
      available_limit = current_account_state[:account][:"available-limit"]
      amount_transaction = transaction_operation[:transaction][:amount]
      case available_limit < amount_transaction do
        true  -> {:error, @insufficient_limit}
        false -> {:ok, current_account_state}
      end
    end

    def validate_high_frequency_small_interval(current_account_state, transaction_operation) do

      transactions = current_account_state[:transactions]
      transaction_time = transaction_operation[:transaction][:time]

      {:ok, end_date} = Timex.parse(transaction_time, "{ISO:Extended}")
      start_date = Timex.shift(end_date, minutes: -2)
      interval = Timex.Interval.new(from: start_date, until: [minutes: 3])

      filtered_transaction_size = transactions
      |> Enum.filter(&(Timex.parse!(&1[:transaction][:time], "{ISO:Extended}") in interval)) 
      |> Enum.count

      if filtered_transaction_size >= 3, do: {:error, @high_frequency_small_interval}, else: {:ok, current_account_state}
    end

    def validate_doubled_transaction(current_account_state, transaction_operation) do

      transactions = current_account_state[:transactions]
      transaction_time = transaction_operation[:transaction][:time]

      {:ok, end_date} = Timex.parse(transaction_time, "{ISO:Extended}")
      start_date = Timex.shift(end_date, minutes: -2)
      interval = Timex.Interval.new(from: start_date, until: [minutes: 3])

      filtered_transaction_size = transactions
      |> Enum.filter(&(Timex.parse!(&1[:transaction][:time], "{ISO:Extended}") in interval))
      |> Enum.filter(&((&1[:transaction][:amount] == transaction_operation[:transaction][:amount]) && 
      (&1[:transaction][:merchant] == transaction_operation[:transaction][:merchant])))
      |> Enum.count

      if filtered_transaction_size == 1, do: {:error, @doubled_transaction}, else: {:ok, current_account_state}
    end
    
end

