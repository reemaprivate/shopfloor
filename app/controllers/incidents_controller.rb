class IncidentsController < ApplicationController
  def index
    @incidents = Incident.includes(:machine).order(created_at: :desc).limit(20)
  end

  def create
    incident = Incident.new(incident_params)
    status = incident.save ? :ok : :unprocessable_entity
    incident = Incident.new if status == :ok
    render turbo_stream: turbo_stream.replace("incident_form",
                                              partial: "incidents/form", locals: { incident: incident }), status: status
  end

  private

  def incident_params
    params.require(:incident).permit(:machine_id, :description)
  end
end