defmodule AccountRulesTest do
    @moduledoc """
      Module for test Account rules
    """
    use ExUnit.Case
    doctest Authorizer.Domain.Account.Rules
  
    alias Authorizer.Domain.Account.Rules
  
    @not_initialized %{account: %{}, violations: [], transactions: []}
    @account_already_initialized "account-already-initialized"

    describe "account" do
      
      test "should validate account with success" do
        current_account_state = @not_initialized
        expected = {:ok, %{account: %{}, transactions: [], violations: []}}
  
        assert expected == Rules.validate_account_initialized(current_account_state)
      end
  
      test "should validate account with error" do
        current_account_state = %{account: %{"active-card": true, "available-limit": 100}}
        
        expected = {:error, @account_already_initialized}
  
        assert expected == Rules.validate_account_initialized(current_account_state)
      end
      
    end
  end
  