defmodule TrellisExampleTest do
  use ExUnit.Case
  doctest TrellisExample

  test "greets the world" do
    assert TrellisExample.hello() == :world
  end
end
