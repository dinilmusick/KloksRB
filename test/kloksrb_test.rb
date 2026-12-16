# frozen_string_literal: true

require "minitest/autorun"
require "kloksrb"

class KloksRBTest < Minitest::Test
  def test_kloksrb_parity
    assert KloksRB::KloksContract.new(id: "c1", kind: "workflow").valid?
    aiko = KloksRB::AikoRuntime.new
    aiko.functions.register("double") { |x| x * 2 }
    aiko.functions.register("inc") { |x| x + 1 }
    assert_equal [6, 7], aiko.orchestrations.execute_pipeline(%w[double inc], 3)

    aiko.graph.add_node("start") { |s| { step: (s[:step] || 0) + 1 } }
    aiko.graph.add_node("end") { |_s| { done: true } }
    aiko.graph.add_edge("start", "end")
    res = aiko.graph.run("start", step: 1)
    assert res[:done]
    assert_equal %w[start end], res[:_visited]

    aiko.backend.route("/ping") { |req| { pong: req[:v] } }
    assert_equal({ ok: true, data: { pong: 42 } }, aiko.client.request("/ping", v: 42))
    assert_equal "play", aiko.semantic.resolve_intent("Play Track")[:intent]

    aiko.wasm.load("math", "add" => ->(a, b) { a + b })
    assert_equal 5, aiko.wasm.call("math", "add", 2, 3)

    aiko.audio.emit(KloksRB::MidiEvent.new(channel: 1, note: 60))
    assert_equal 1, aiko.audio.events.length
  end
end
