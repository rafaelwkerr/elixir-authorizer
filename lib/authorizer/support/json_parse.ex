defmodule Authorizer.JsonParse do
  @moduledoc """
      Module responsible for parse json
  """
  
  def encode(data) do
    with {_, data} <- JSON.encode(data) do
      data
    end
  end
   
  def decode(data) do
    with {_, data} <- JSON.decode(data) do
     data
    end
  end

end
