
output "pihole_ip" {
  value = module.pihole.ipv4
}

output "grafana_ip" {
  value = module.grafana.ipv4
}

output "prometheus_ip" {
  value = module.prometheus.ipv4
}