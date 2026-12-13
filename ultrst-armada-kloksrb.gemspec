Gem::Specification.new do |spec|
  spec.name          = "ultrst-armada-kloksrb"
  spec.version       = "0.1.0"
  spec.authors       = ["dinilmusick"]
  spec.summary       = "ULTRST-Armada reusable backend capabilities built on KrnlRB (Skipo ecosystem)"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.files         = Dir["lib/**/*.rb"]
  spec.require_paths = ["lib"]
  spec.add_dependency "ultrst-armada-gutrb", ">= 0.1.0"
  spec.add_dependency "ultrst-armada-krnlrb", ">= 0.1.0"
end
