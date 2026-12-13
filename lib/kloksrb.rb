# frozen_string_literal: true

require "gutrb"
require "krnlrb"

module KloksRB
  VERSION = "0.1.0"

  class CapabilityRegistry
    def initialize(kernel: KrnlRB::KernelRegistry.new)
      @kernel = kernel
      @capabilities = {}
    end

    attr_reader :kernel

    def register(slug, &handler)
      normalized = GutRB.normalize_slug(slug)
      GutRB.invariant(!normalized.empty?, "Capability slug is required")
      @capabilities[normalized] = handler
      @kernel.register(normalized, &handler) if block_given?
      normalized
    end

    def invoke(slug, payload = {})
      normalized = GutRB.normalize_slug(slug)
      raise KeyError, "Unknown capability: #{slug}" unless @capabilities.key?(normalized)

      @kernel.dispatch(normalized, payload)
    end

    def list
      @capabilities.keys
    end
  end
end
