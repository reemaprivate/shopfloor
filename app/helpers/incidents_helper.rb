module IncidentsHelper
  def severity_classes(sev)
    { "critical" => "bg-red-100 text-red-800", "high" => "bg-orange-100 text-orange-800",
      "medium" => "bg-yellow-100 text-yellow-800" }.fetch(sev, "bg-green-100 text-green-800")
  end
end