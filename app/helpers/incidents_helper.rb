module IncidentsHelper
  SEVERITY_STYLES = {
    "critical" => { border: "border-red-700",     badge: "bg-red-700 text-white" },
    "high"     => { border: "border-orange-600",  badge: "bg-orange-700 text-white" },
    "medium"   => { border: "border-amber-400",   badge: "bg-amber-300 text-slate-900" },
    "low"      => { border: "border-emerald-600", badge: "bg-emerald-700 text-white" }
  }.freeze

  def severity_border(incident)
    return "border-slate-300" unless incident.done?
    SEVERITY_STYLES.dig(incident.severity, :border) || "border-slate-300"
  end

  def severity_badge(severity)
    SEVERITY_STYLES.dig(severity, :badge) || "bg-slate-200 text-slate-900"
  end
end