class EnrichIncidentJob < ApplicationJob
  queue_as :default
  retry_on Net::ReadTimeout, wait: 5.seconds, attempts: 3

  def perform(incident)
    result = Ai::IncidentAnalyzer.new(incident.description, incident.machine.name).call
    incident.update!(result.merge(ai_status: :done))
  rescue Ai::IncidentAnalyzer::Error => e
    Rails.logger.error("AI triage failed for incident #{incident.id}: #{e.message}")
    incident.update!(ai_status: :failed)
  end
end