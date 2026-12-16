# frozen_string_literal: true

require "gutrb"
require "krnlrb"
require "frnlrb"

module KloksRB
  VERSION = "0.1.0"

  KloksContract = Struct.new(:id, :kind, :version, keyword_init: true) do
    def initialize(id:, kind:, version: "0.1.0")
      super
    end

    def valid?
      !GutRB::StringConcepts.blank?(id) && !GutRB::StringConcepts.blank?(kind)
    end
  end

  class FunctionRegistry
    def initialize
      @fns = {}
    end

    def register(name, &block)
      @fns[name] = block
    end

    def invoke(name, *args)
      raise KeyError, "Unknown function: #{name}" unless @fns.key?(name)

      @fns[name].call(*args)
    end

    def list_names
      @fns.keys.sort
    end
  end

  class StateGraph
    def initialize
      @nodes = {}
      @edges = Hash.new { |h, k| h[k] = [] }
    end

    def add_node(node_id, &block)
      @nodes[node_id] = block
    end

    def add_edge(src, dst)
      @edges[src] << dst
    end

    def run(start, state = {})
      cur = start
      visited = []
      ctx = state.dup
      while cur && !visited.include?(cur)
        visited << cur
        ctx.merge!(@nodes[cur].call(ctx)) if @nodes.key?(cur)
        cur = @edges[cur].first
      end
      ctx[:_visited] = visited
      ctx
    end
  end

  class OrchestrationEngine
    attr_reader :functions

    def initialize(functions = FunctionRegistry.new)
      @functions = functions
    end

    def execute_pipeline(steps, payload)
      cur = payload
      steps.map do |step|
        cur = @functions.invoke(step, cur)
      end
    end
  end

  class KloksBackend
    def initialize
      @handlers = {}
    end

    def route(endpoint, &block)
      @handlers[endpoint] = block
    end

    def handle(endpoint, req = {})
      return { ok: false, error: "not_found" } unless @handlers.key?(endpoint)

      { ok: true, data: @handlers[endpoint].call(req) }
    end
  end

  class KloksClient
    def initialize(backend)
      @backend = backend
    end

    def request(endpoint, payload = {})
      @backend.handle(endpoint, payload)
    end
  end

  class SemanticRuntime
    def resolve_intent(utterance)
      tokens = utterance.to_s.strip.downcase.split
      { intent: tokens.first || "none", tokens: tokens }
    end
  end

  class WasmRuntime
    def initialize
      @modules = {}
    end

    def load(name, exports)
      @modules[name] = exports.dup
    end

    def call(mod, export, *args)
      @modules.fetch(mod).fetch(export).call(*args)
    end
  end

  MidiEvent = Struct.new(:channel, :note, :velocity, :kind, keyword_init: true) do
    def initialize(channel:, note:, velocity: 100, kind: "note_on")
      super
    end
  end

  class AudioMidiEngine
    attr_reader :bpm, :events

    def initialize(bpm = 120)
      @bpm = bpm
      @events = []
    end

    def emit(ev)
      @events << ev
    end
  end

  class AikoRuntime
    attr_reader :kernel, :frontend, :functions, :orchestrations, :graph, :backend, :client, :semantic, :wasm, :audio

    def initialize
      @kernel = KrnlRB::ServiceRuntime.new
      @frontend = FrnlRB::FrontendFacade.new(@kernel)
      @functions = FunctionRegistry.new
      @orchestrations = OrchestrationEngine.new(@functions)
      @graph = StateGraph.new
      @backend = KloksBackend.new
      @client = KloksClient.new(@backend)
      @semantic = SemanticRuntime.new
      @wasm = WasmRuntime.new
      @audio = AudioMidiEngine.new
    end
  end
end
