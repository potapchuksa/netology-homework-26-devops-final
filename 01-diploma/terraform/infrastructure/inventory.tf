resource "local_file" "ansible_inventory" {
  filename = abspath("${path.module}/../../ansible/inventory.ini")

  content = <<-EOF
    [bastion]
    bastion ansible_host=${yandex_compute_instance.node["bastion"].network_interface[0].nat_ip_address}

    [masters]
    k8s-master ansible_host=${yandex_compute_instance.node["k8s-master"].network_interface[0].ip_address}

    [workers]
    k8s-worker-1 ansible_host=${yandex_compute_instance.node["k8s-worker-1"].network_interface[0].ip_address}
    k8s-worker-2 ansible_host=${yandex_compute_instance.node["k8s-worker-2"].network_interface[0].ip_address}

    [k8s:children]
    masters
    workers

    [bastion:vars]
    ansible_user=${var.ssh_user}

    [k8s:vars]
    ansible_user=${var.ssh_user}
    ansible_ssh_common_args=-o ProxyJump=${var.ssh_user}@${yandex_compute_instance.node["bastion"].network_interface[0].nat_ip_address}
  EOF
}
