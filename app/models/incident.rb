class Incident < ApplicationRecord
  belongs_to :machine
  enum :ai_status, { pending: "pending", done: "done", failed: "failed" }, default: "pending"
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }

  after_create_commit -> { broadcast_prepend_to "incidents", target: "incidents" }
  after_create_commit -> { EnrichIncidentJob.perform_later(self) }
  after_update_commit -> { broadcast_replace_to "incidents" }
end