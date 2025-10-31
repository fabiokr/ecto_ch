defmodule Ecto.Integration.JsonTest do
  use Ecto.Integration.Case
  import Ecto.Query, only: [from: 2]

  @moduletag :json

  alias Ecto.Integration.TestRepo
  alias EctoClickHouse.Integration.Setting

  defmodule EventV2 do
    use Ecto.Schema

    @primary_key false
    schema "json_nested" do
      field :user_id, Ch, type: "UInt32"
      field :data, Ch, type: "JSON"
    end
  end

  test "basic" do
    TestRepo.query!("""
    CREATE TABLE json_nested
      (
          `user_id` UInt32,
          `data` JSON(attributes JSON(timestamp UInt64))
      )
      ENGINE = MergeTree
      PRIMARY KEY (user_id)
      ORDER BY (user_id)
      SETTINGS index_granularity = 8192
      ;
    """)

    on_exit(fn -> TestRepo.query!("DROP TABLE json_nested") end)

    TestRepo.insert_all(EventV2, [
      %{
        user_id: 1,
        data: %{"attributes" => %{"timestamp" => 1234567890}}
      }
    ])

      IO.inspect(TestRepo.all(from s in EventV2, select: s.data))
  end
end
