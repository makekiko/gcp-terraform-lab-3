# 1. VPC (Віртуальна мережа)
resource "google_compute_network" "vpc" {
  name                    = "vpc-${var.student_name}"
  auto_create_subnetworks = false # Важливо: ми створюємо самі
}

# 2. Subnets (Підмережі)
resource "google_compute_subnetwork" "subnet_a" {
  name          = "subnet-a-${var.student_name}"
  ip_cidr_range = var.subnet_a_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_subnetwork" "subnet_b" {
  name          = "subnet-b-${var.student_name}"
  ip_cidr_range = var.subnet_b_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

# 3. Firewall (Правила доступу)
resource "google_compute_firewall" "allow_ssh_web" {
  name    = "allow-ssh-web-${var.student_name}"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22", tostring(var.web_port)]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web-server"]
}

# 4. Динамічний пошук образу (аналог пошуку AMI)
data "google_compute_image" "ubuntu" {
  family  = "ubuntu-2404-lts-amd64"
  project = "ubuntu-os-cloud"
}

# 5. Віртуальна машина (Compute Engine)
resource "google_compute_instance" "vm" {
  name         = "vm-${var.student_name}"
  machine_type = "e2-micro" # Безкоштовний рівень (Free Tier)
  zone         = var.zone_a
  tags         = ["web-server"] # Зв'язок з Firewall

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu.self_link
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet_a.id
    access_config {
      # Наявність цього блоку дає машині публічну IP-адресу
    }
  }

  # Передача скрипта з автоматичним виправленням символів Windows (CRLF -> LF)
  metadata_startup_script = replace(templatefile("${path.module}/bootstrap.tftpl", {
    web_port    = var.web_port
    server_name = var.server_name
    doc_root    = var.doc_root
  }), "\r\n", "\n")
}