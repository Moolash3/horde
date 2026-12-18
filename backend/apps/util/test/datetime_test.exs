defmodule Util.DateTimeTest do
  use ExUnit.Case

  describe "truncate minute: 10" do
    test ":00 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:00:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 0
    end

    test ":15 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:15:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 10
    end

    test ":24 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:24:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 20
    end

    test ":37 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:37:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 30
    end

    test ":42 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:42:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 40
    end

    test ":59 timestamp" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:59:23Z")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.minute == 50
    end

    test "timestamp with timezone" do
      {:ok, from, _} = DateTime.from_iso8601("2020-04-17T07:00:23-05:00")
      assert result = Util.DateTime.truncate(from, minute: 10)
      assert result.hour == 12
      assert result.minute == 0
      assert result.second == 0
      assert result.microsecond == {0, 0}
    end
  end
end
