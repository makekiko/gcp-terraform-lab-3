output "vm_name" {
  value = google_compute_instance.vm.name
}

output "vm_ip" {
  value = google_compute_instance.vm.network_interface[0].access_config[0].nat_ip
}

output "image_used" {
  value = data.google_compute_image.ubuntu.self_link
}

output "website_url" {
  value = "http://${google_compute_instance.vm.network_interface[0].access_config[0].nat_ip}:${var.web_port}"
}