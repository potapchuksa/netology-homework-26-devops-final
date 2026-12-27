data "yandex_compute_image" "debian" {
  family = var.vm_image_family
}

locals {
  nodes = {
    bastion = {
      zone   = "ru-central1-a"
      subnet = "a"
      nat    = true
      sg     = "bastion"
    }
    k8s-master = {
      zone   = "ru-central1-a"
      subnet = "a"
      nat    = false
      sg     = "k8s"
    }
    k8s-worker-1 = {
      zone   = "ru-central1-e"
      subnet = "e"
      nat    = false
      sg     = "k8s"
      memory = 4
    }
    k8s-worker-2 = {
      zone   = "ru-central1-d"
      subnet = "d"
      nat    = false
      sg     = "k8s"
      memory = 4
    }
  }
}

resource "yandex_compute_instance" "node" {
  for_each = local.nodes

  name        = each.key
  hostname    = each.key
  platform_id = var.vm_platform
  zone        = each.value.zone

  resources {
    cores         = var.vm_cores
    memory        = try(each.value.memory, var.vm_memory)
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.debian.id
      type     = "network-hdd"
      size     = var.vm_disk_size
    }
  }

  scheduling_policy {
    preemptible = true
  }

  allow_stopping_for_update = true

  network_interface {
    subnet_id = yandex_vpc_subnet.diplom[each.value.subnet].id
    nat       = each.value.nat
    security_group_ids = [
      each.value.sg == "bastion" ? yandex_vpc_security_group.bastion.id : yandex_vpc_security_group.k8s.id
    ]
  }

  metadata = {
    user-data = <<-EOF
      #cloud-config
      users:
        - name: debian
          groups: sudo
          shell: /bin/bash
          sudo: "ALL=(ALL) NOPASSWD:ALL"
          ssh_authorized_keys:
            - ${var.ssh_key}
    EOF
  }

  labels = {
    project = "diplom"
  }
}
