require_relative "test_helper"

class TestJSON < Minitest::Test
  def test_json_strings_are_equal_despite_different_hash_insertion_order
    left = { foo: "bar" }
    left[:baz] = "qux"

    right = { baz: "qux" }
    right[:foo] = "bar"

    assert_equal Que.serialize_json(left), Que.serialize_json(right)
    assert_equal Que.serialize_json([left]), Que.serialize_json([right])
    assert_equal Que.serialize_json({ root: left }), Que.serialize_json({ root: right })
  end

  def test_whole_floats_stay_floats_once_read_back
    args = [1.0, 0.6, 1, { amount: 2.0, nested: [{ rate: 30.0 }] }]

    read_back = Que.deserialize_json(Que.serialize_json(args))

    # inspect, since 1 == 1.0
    assert_equal args.inspect, read_back.inspect
    assert_equal Que.serialize_json(args), Que.serialize_json(read_back)
  end

  def test_other_values_keep_their_serialization
    args = [Time.utc(2026, 12, 22, 10), Date.new(2026, 12, 22), BigDecimal("1.5"), :symbol, nil, true, "1.0", 1.0e20, 0.1]

    assert_equal JSON.neat_generate(args, sort: true), Que.serialize_json(args)
  end
end
