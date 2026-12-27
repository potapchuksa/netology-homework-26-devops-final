resource "yandex_vpc_security_group" "bastion" {
  name       = "diplom-bastion"
  network_id = yandex_vpc_network.diplom.id

  ingress {
    description    = "SSH"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "HTTP"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "Исходящий трафик"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "k8s" {
  name       = "diplom-k8s"
  network_id = yandex_vpc_network.diplom.id

  ingress {
    description       = "SSH с бастиона"
    protocol          = "TCP"
    port              = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }

  ingress {
    description       = "Трафик узлов кластера"
    protocol          = "ANY"
    predefined_target = "self_security_group"
  }

  ingress {
    description       = "API Kubernetes с бастиона"
    protocol          = "TCP"
    port              = 6443
    security_group_id = yandex_vpc_security_group.bastion.id
  }

  ingress {
    description       = "NodePort приложения с бастиона"
    protocol          = "TCP"
    port              = 30080
    security_group_id = yandex_vpc_security_group.bastion.id
  }

  ingress {
    description       = "NodePort Grafana с бастиона"
    protocol          = "TCP"
    port              = 30300
    security_group_id = yandex_vpc_security_group.bastion.id
  }

  egress {
    description    = "Исходящий трафик"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
