require "test_helper"

# Place at: test/services/ai/incident_analyzer_test.rb
# Run with: bin/rails test test/services/ai/incident_analyzer_test.rb
#
# These tests never call the real API. Each test replaces the private
# `request` method on a single analyzer instance with a canned response.
class IncidentAnalyzerTest < ActiveSupport::TestCase
  setup do
    @original_key = ENV["ANTHROPIC_API_KEY"]
    ENV["ANTHROPIC_API_KEY"] = "test-key" # so `call` takes the real (stubbed) path
  end

  teardown do
    if @original_key.nil?
      ENV.delete("ANTHROPIC_API_KEY")
    else
      ENV["ANTHROPIC_API_KEY"] = @original_key
    end
  end

  # Builds an analyzer whose `request` returns `response_text` instead of
  # calling the network, then runs `call`.
  def analyze(response_text, description: "Hydraulic leak near the press")
    analyzer = Ai::IncidentAnalyzer.new(description, "Hydraulic Press 02")
    analyzer.define_singleton_method(:request) { response_text }
    analyzer.call
  end

  def json(overrides = {})
    {
      "severity" => "high",
      "category" => "mechanical",
      "summary" => "Hydraulic leak at press.",
      "suggested_action" => "Stop the press and inspect the seals."
    }.merge(overrides).to_json
  end

  # --- happy path -----------------------------------------------------------

  test "valid response passes through unchanged" do
    result = analyze(json)

    assert_equal "high", result[:severity]
    assert_equal "mechanical", result[:category]
    assert_equal "Hydraulic leak at press.", result[:ai_summary]
    assert_equal "Stop the press and inspect the seals.", result[:suggested_action]
  end

  test "every allowed severity and category is accepted" do
    Ai::IncidentAnalyzer::SEVERITIES.each do |severity|
      assert_equal severity, analyze(json("severity" => severity))[:severity]
    end

    Ai::IncidentAnalyzer::CATEGORIES.each do |category|
      assert_equal category, analyze(json("category" => category))[:category]
    end
  end

  test "markdown code fences around the JSON are stripped" do
    result = analyze("```json\n#{json}\n```")

    assert_equal "high", result[:severity]
    assert_equal "mechanical", result[:category]
  end

  # --- validation and fallbacks ---------------------------------------------

  test "unknown severity falls back to medium" do
    assert_equal "medium", analyze(json("severity" => "apocalyptic"))[:severity]
  end

  test "unknown category falls back to other" do
    assert_equal "other", analyze(json("category" => "gremlins"))[:category]
  end

  test "bad severity and bad category fall back to medium and other together" do
    result = analyze(json("severity" => "apocalyptic", "category" => "gremlins"))

    assert_equal "medium", result[:severity]
    assert_equal "other", result[:category]
  end

  test "severity and category are case sensitive, so wrong casing falls back" do
    result = analyze(json("severity" => "CRITICAL", "category" => "Safety"))

    assert_equal "medium", result[:severity]
    assert_equal "other", result[:category]
  end

  test "non-string severity and category fall back" do
    result = analyze(json("severity" => 5, "category" => ["safety"]))

    assert_equal "medium", result[:severity]
    assert_equal "other", result[:category]
  end

  test "missing fields fall back to defaults and empty strings" do
    result = analyze({}.to_json)

    assert_equal "medium", result[:severity]
    assert_equal "other", result[:category]
    assert_equal "", result[:ai_summary]
    assert_equal "", result[:suggested_action]
  end

  test "overlong summary and suggested action are truncated" do
    result = analyze(json("summary" => "a" * 500, "suggested_action" => "b" * 500))

    assert_equal 200, result[:ai_summary].length
    assert_equal 300, result[:suggested_action].length
  end

  # --- malformed responses --------------------------------------------------

  test "text that is not JSON raises an analyzer error" do
    assert_raises(Ai::IncidentAnalyzer::Error) { analyze("Sorry, I cannot help with that.") }
  end

  test "empty or nil response raises an analyzer error" do
    assert_raises(Ai::IncidentAnalyzer::Error) { analyze("") }
    assert_raises(Ai::IncidentAnalyzer::Error) { analyze(nil) }
  end

  test "valid JSON that is not an object raises an analyzer error" do
    assert_raises(Ai::IncidentAnalyzer::Error) { analyze("[1, 2, 3]") }
    assert_raises(Ai::IncidentAnalyzer::Error) { analyze("42") }
  end

  # --- demo mode ------------------------------------------------------------

  test "without an API key it returns demo output and never calls the API" do
    ENV.delete("ANTHROPIC_API_KEY")

    analyzer = Ai::IncidentAnalyzer.new("Spindle is vibrating", "CNC Mill 01")
    analyzer.define_singleton_method(:request) { raise "API must not be called in demo mode" }
    result = analyzer.call

    assert_includes Ai::IncidentAnalyzer::SEVERITIES, result[:severity]
    assert_includes result[:ai_summary], "Demo mode"
  end
end