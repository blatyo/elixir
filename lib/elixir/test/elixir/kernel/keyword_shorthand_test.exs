# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2021 The Elixir Team

Code.require_file("../test_helper.exs", __DIR__)

defmodule Kernel.KeywordShorthandTest do
  use ExUnit.Case, async: true

  defmodule User do
    defstruct [:name, :age]
  end

  defp kw(opts), do: opts

  test "builds keyword lists, maps and structs" do
    foo = 1
    bar = 2

    assert [foo:, bar:] == [foo: 1, bar: 2]
    assert [a: 0, foo:] == [a: 0, foo: 1]
    assert %{foo:, bar:} == %{foo: 1, bar: 2}
    assert %{"key" => 0, foo:} == %{"key" => 0, foo: 1}

    name = "José"
    assert %User{name:} == %User{name: "José"}
  end

  test "updates maps and structs" do
    name = "Allen"
    assert %{%{name: "José", age: 1} | name:} == %{name: "Allen", age: 1}
    assert %{%User{name: "José"} | name:} == %User{name: "Allen"}

    user = %User{name: "José", age: 1}
    age = 2
    assert %User{user | name:} == %User{name: "Allen", age: 1}
    assert %User{user | name:, age:} == %User{name: "Allen", age: 2}
  end

  test "passes keyword arguments" do
    foo = 1
    assert kw(foo:) == [foo: 1]
    assert kw(foo:, bar: 2) == [foo: 1, bar: 2]
    assert Keyword.get([foo:], :foo) == 1
  end

  test "binds variables in patterns" do
    %{foo:, bar:} = %{foo: 1, bar: 2}
    assert foo == 1
    assert bar == 2

    [foo:] = [foo: 3]
    assert foo == 3

    assert {:ok, 4} == with({:ok, %{id:}} <- {:ok, %{id: 4}}, do: {:ok, id})
    assert Enum.map([%{id: 5}], fn %{id:} -> id end) == [5]

    assert (case %User{age: 6} do
              %User{age:} -> age
            end) == 6
  end

  test "pins variables in patterns" do
    foo = 1
    assert %{^foo:} = %{foo: 1}
    assert [^foo:] = [foo: 1]

    assert_raise MatchError, fn -> %{^foo:} = Process.get(:unused_key, %{foo: 2}) end
    refute match?(%{^foo:}, %{foo: 2})
  end

  test "works with __MODULE__" do
    assert %{__MODULE__:} == %{__MODULE__: Kernel.KeywordShorthandTest}
  end

  test "is hygienic in quote" do
    assert quote(do: %{foo:}) == quote(do: %{foo: foo})
  end

  test "reports undefined variables" do
    assert_raise CompileError, fn ->
      ExUnit.CaptureIO.capture_io(:stderr, fn -> Code.eval_string("%{undefined_var:}") end)
    end
  end

  test "reports pin outside of patterns" do
    assert_raise CompileError, fn ->
      ExUnit.CaptureIO.capture_io(:stderr, fn -> Code.eval_string("foo = 1; %{^foo:}") end)
    end
  end
end
