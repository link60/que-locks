require "neatjson"

# For comparing job args, the JSON serialization of them is used
# This patches Que to use a stable json serialization that is independent of the insertion order of keys into hash arguments
module Que::Locks::JSONExtensions
  # Que also stores the job args with this serialization, and neatjson writes 1.0 as 1: the job would read an Integer back.
  # neatjson has no option for it, but it calls to_json on the objects it doesn't know.
  WholeFloat = Struct.new(:value) do
    def to_json(*)
      value.to_s
    end
  end

  def serialize_json(object)
    JSON.neat_generate(keep_whole_floats(object), sort: true)
  end

  private

  def keep_whole_floats(object)
    case object
    when Hash then object.transform_values { |value| keep_whole_floats(value) }
    when Array then object.map { |value| keep_whole_floats(value) }
    when Float then object.finite? && object == object.to_i ? WholeFloat.new(object) : object
    else object
    end
  end
end

Que.singleton_class.send(:prepend, Que::Locks::JSONExtensions)
